import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/complaint.dart';
import '../providers/app_state.dart';
import '../providers/complaint_provider.dart';
import '../services/tts_service.dart';
import '../theme.dart';
import '../utils/strings.dart';
import '../widgets/async_view.dart';
import '../widgets/history_timeline.dart';
import '../widgets/notification_card.dart';
import '../widgets/status_chip.dart';

class CitizenComplaintDetailScreen extends StatefulWidget {
  const CitizenComplaintDetailScreen(this.id, {super.key});
  final int id;

  @override
  State<CitizenComplaintDetailScreen> createState() => _CitizenComplaintDetailScreenState();
}

class _CitizenComplaintDetailScreenState extends State<CitizenComplaintDetailScreen> {
  bool _busy = false;
  String? _error;

  final _tts = TtsService();
  bool _autoSpoken = false; // once per screen visit
  bool _speaking = false, _noVoice = false;
  int _play = 0;

  /// No reading aloud from a backgrounded app.
  late final _lifecycle = AppLifecycleListener(
    onHide: () {
      if (_speaking) _stop();
    },
  );

  @override
  void dispose() {
    _lifecycle.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _lifecycle; // late: touch it to start listening
    Future.microtask(_load); // notifying during build is not allowed
  }

  Future<void> _load() async {
    if (!mounted) return;
    final p = context.read<ComplaintProvider>();
    await p.loadDetail(widget.id);
    final c = p.detail;
    if (!mounted || p.detailError != null || c?.id != widget.id) return;
    if (c!.status != 'RESOLVED') {
      if (_speaking) _stop();
    } else if (!_autoSpoken) {
      _speak(c);
    }
  }

  Future<void> _speak(Complaint c) async {
    _autoSpoken = true;
    final play = ++_play;
    setState(() {
      _speaking = true;
      _noVoice = false;
    });
    final ok = await _tts.speak(resolvedMessage(c));
    if (!mounted || play != _play) return; // stopped or restarted meanwhile
    setState(() {
      _speaking = false;
      _noVoice = !ok;
    });
  }

  void _stop() {
    _play++;
    _tts.stop();
    setState(() => _speaking = false);
  }

  Future<void> _verify(bool accepted) async {
    if (_busy) return;
    _stop();
    _autoSpoken = true; // answered: do not read it out again
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await context.read<ComplaintProvider>().verify(widget.id, accepted);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ComplaintProvider>();
    final lang = context.watch<AppState>().responseLanguage;
    final c = p.detail?.id == widget.id ? p.detail : null;
    final last = c == null || p.history.isEmpty ? null : p.history.last;

    return Scaffold(
      appBar: AppBar(title: Text(c?.complaintNumber ?? '')),
      body: SafeArea(
        child: AsyncView(
          hasData: c != null,
          error: p.detailError,
          onRetry: _load,
          child: () => RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    if (c!.status == 'RESOLVED')
                      NotificationCard(
                        message: resolvedMessage(c).map((part) => part.$2).join(' '),
                        lang: c.preferredLanguage,
                        speaking: _speaking,
                        noVoice: _noVoice,
                        onToggle: _speaking ? _stop : () => _speak(c),
                      ),
                    if (_error != null) ErrorText(_error!),
                    if (c.status == 'RESOLVED') _verifyCard(lang),
                    if (c.status == 'CITIZEN_VERIFIED')
                      _Banner(tr(lang, 'confirmed'), const Color(0xFFDDF3E4), success),
                    if (c.status == 'IN_PROGRESS' && last?.oldStatus == 'RESOLVED')
                      _Banner(tr(lang, 'reopened'), const Color(0xFFFDEFD3), const Color(0xFF7A4B00)),
                    _infoCard(c, lang),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 16,
                          children: [
                            Text(tr(lang, 'updates'), style: Theme.of(context).textTheme.titleMedium),
                            HistoryTimeline(p.history, lang: lang),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _verifyCard(String lang) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          ElevatedButton(
            onPressed: _busy ? null : () => _verify(true),
            style: ElevatedButton.styleFrom(backgroundColor: success, minimumSize: const Size.fromHeight(60)),
            child: Text(tr(lang, 'yes_resolved'), textAlign: TextAlign.center),
          ),
          OutlinedButton(
            onPressed: _busy ? null : () => _verify(false),
            style: OutlinedButton.styleFrom(
              foregroundColor: alert,
              side: const BorderSide(color: alert, width: 2),
              minimumSize: const Size.fromHeight(60),
            ),
            child: Text(tr(lang, 'no_resolved'), textAlign: TextAlign.center),
          ),
        ],
      ),
    ),
  );

  Widget _infoCard(Complaint c, String lang) {
    final done = c.status == 'RESOLVED' || c.status == 'CITIZEN_VERIFIED';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(child: Text(tr(lang, c.category), style: Theme.of(context).textTheme.titleLarge)),
                StatusChip(c.status, lang: lang),
              ],
            ),
            Text(c.normalisedDescription, style: Theme.of(context).textTheme.bodyMedium),
            Text(
              [?c.location, ?c.assignedOfficer].join(' · '),
              style: const TextStyle(fontSize: 15, color: secondaryText),
            ),
            if (done && c.resolutionRemarks != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      tr(lang, 'resolution'),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: secondaryText),
                    ),
                    Text(c.resolutionRemarks!, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner(this.text, this.background, this.foreground);
  final String text;
  final Color background, foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(16)),
    child: Text(
      text,
      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: foreground),
    ),
  );
}
