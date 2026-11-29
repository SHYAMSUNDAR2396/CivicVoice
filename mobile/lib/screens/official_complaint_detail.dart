import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/complaint.dart';
import '../providers/complaint_provider.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/strings.dart';
import '../widgets/async_view.dart';
import '../widgets/history_timeline.dart';
import '../widgets/info_row.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_chip.dart';

const _officers = ['Ravi Kumar', 'Priya Devi', 'Mohammed Ali']; // demo list

/// English only.
class OfficialComplaintDetailScreen extends StatefulWidget {
  const OfficialComplaintDetailScreen(this.id, {super.key});
  final int id;

  @override
  State<OfficialComplaintDetailScreen> createState() => _OfficialComplaintDetailScreenState();
}

class _OfficialComplaintDetailScreenState extends State<OfficialComplaintDetailScreen> {
  final _remarks = TextEditingController();
  String? _officer; // picked in the dropdown
  String? _error;
  bool _needsRemarks = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load); // notifying during build is not allowed
  }

  @override
  void dispose() {
    _remarks.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted) await context.read<OfficialProvider>().loadDetail(widget.id);
  }

  Future<void> _save(Future<String?> Function(OfficialProvider) action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await action(context.read<OfficialProvider>());
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  void _resolve() {
    final remarks = _remarks.text.trim();
    if (remarks.isEmpty) {
      setState(() => _needsRemarks = true);
      return;
    }
    _save((p) => p.setStatus(widget.id, 'RESOLVED', remarks: remarks));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OfficialProvider>();
    final c = p.detail?.id == widget.id ? p.detail : null;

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
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    _infoCard(c!),
                    _transcript(c),
                    _actionCard(c),
                    Card(
                      child: _pad([
                        Text('History', style: Theme.of(context).textTheme.titleMedium),
                        HistoryTimeline(p.history, lang: officialLang),
                      ]),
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

  Widget _pad(List<Widget> children) => Padding(
    padding: const EdgeInsets.all(18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: children),
  );

  Widget _pair(Widget a, Widget b) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 14,
    children: [
      Expanded(child: a),
      Expanded(child: b),
    ],
  );

  Widget _infoCard(Complaint c) => Card(
    child: _pad([
      Row(
        spacing: 8,
        children: [
          Expanded(child: Text(c.category, style: Theme.of(context).textTheme.titleLarge)),
          StatusChip(c.status, lang: officialLang),
        ],
      ),
      Text(c.normalisedDescription, style: Theme.of(context).textTheme.bodyMedium),
      _pair(
        InfoRow('Location', c.location ?? '-', bold: true),
        InfoRow('Duration', c.duration ?? '-', bold: true),
      ),
      _pair(
        InfoRow('Department', c.department, bold: true),
        InfoRow('Priority', c.priority, bold: true, color: c.priority == 'High' ? alert : null),
      ),
      _pair(
        InfoRow('Submitted', fmtDateTime(c.createdAt), bold: true),
        InfoRow('Officer', c.assignedOfficer ?? 'Not assigned', bold: true),
      ),
      if (c.resolutionRemarks != null) InfoRow('Resolution remarks', c.resolutionRemarks!),
    ]),
  );

  Widget _transcript(Complaint c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    decoration: BoxDecoration(color: const Color(0xFFE9EDF2), borderRadius: BorderRadius.circular(16)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        const Text(
          "Citizen's original words (unchanged)",
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: secondaryText),
        ),
        Text(c.originalTranscript, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );

  Widget _actionCard(Complaint c) => Card(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: teal, width: 2),
    ),
    child: _pad([
      Text('Next action', style: Theme.of(context).textTheme.titleMedium),
      ...switch (c.status) {
        'NEW' => [
          _officerPicker(c),
          PrimaryButton(label: 'Assign', loading: _busy, onPressed: () => _assign(c)),
        ],
        'ASSIGNED' => [
          PrimaryButton(
            label: 'Start work (In Progress)',
            loading: _busy,
            onPressed: () => _save((p) => p.setStatus(c.id, 'IN_PROGRESS')),
          ),
          _officerPicker(c),
          OutlinedButton(onPressed: _busy ? null : () => _assign(c), child: const Text('Reassign')),
        ],
        'IN_PROGRESS' => [
          TextField(
            controller: _remarks,
            enabled: !_busy,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) {
              if (_needsRemarks) setState(() => _needsRemarks = false);
            },
            decoration: InputDecoration(
              labelText: 'Resolution remarks (required)',
              alignLabelWithHint: true,
              errorText: _needsRemarks ? 'Enter what was done before resolving.' : null,
            ),
          ),
          PrimaryButton(label: 'Mark Resolved', color: success, loading: _busy, onPressed: _resolve),
        ],
        'RESOLVED' => [const Text('Waiting for the citizen to confirm the fix.')],
        'CITIZEN_VERIFIED' => [const Text('Closed. The citizen confirmed the fix.')],
        _ => const <Widget>[],
      },
      if (_error != null) ErrorText(_error!),
    ]),
  );

  String _selected(Complaint c) =>
      _officer ?? (_officers.contains(c.assignedOfficer) ? c.assignedOfficer! : _officers.first);

  void _assign(Complaint c) {
    final officer = _selected(c);
    _save((p) => p.assign(c.id, officer));
  }

  Widget _officerPicker(Complaint c) => DropdownButtonFormField<String>(
    initialValue: _selected(c),
    isExpanded: true,
    decoration: const InputDecoration(labelText: 'Assign an officer'),
    items: [for (final o in _officers) DropdownMenuItem(value: o, child: Text(o))],
    onChanged: _busy ? null : (v) => setState(() => _officer = v),
  );
}
