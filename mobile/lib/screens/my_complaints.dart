import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/complaint.dart';
import '../providers/app_state.dart';
import '../providers/complaint_provider.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/strings.dart';
import '../widgets/async_view.dart';
import '../widgets/status_chip.dart';

// ponytail: demo shows all complaints; filter by device-stored ids when real accounts exist
class MyComplaintsScreen extends StatefulWidget {
  const MyComplaintsScreen({super.key});

  @override
  State<MyComplaintsScreen> createState() => _MyComplaintsScreenState();
}

class _MyComplaintsScreenState extends State<MyComplaintsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_load); // notifying during build is not allowed
  }

  Future<void> _load() async {
    if (mounted) await context.read<ComplaintProvider>().loadList();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ComplaintProvider>();
    final lang = context.watch<AppState>().responseLanguage;
    return Scaffold(
      appBar: AppBar(title: Text(tr(lang, 'my_complaints'))),
      body: SafeArea(
        child: AsyncView(
          hasData: p.complaints != null,
          error: p.listError,
          onRetry: _load,
          child: () => RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (p.complaints!.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 120),
                    child: Column(
                      spacing: 16,
                      children: [
                        const Icon(Icons.inbox_outlined, size: 64, color: muted),
                        Text(tr(lang, 'no_complaints')),
                      ],
                    ),
                  ),
                for (final c in p.complaints!)
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: _ComplaintCard(c, lang)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ComplaintCard extends StatelessWidget {
  const _ComplaintCard(this.c, this.lang);
  final Complaint c;
  final String lang;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.go('/citizen/complaints/${c.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    '${c.complaintNumber} · ${fmtDate(c.createdAt)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: muted,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                StatusChip(c.status, lang: lang),
              ],
            ),
            Text(tr(lang, c.category), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
            if (c.location != null)
              Text(c.location!, style: const TextStyle(fontSize: 15, color: secondaryText)),
            if (c.status == 'RESOLVED')
              Text(
                tr(lang, 'please_confirm'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: teal),
              ),
          ],
        ),
      ),
    ),
  );
}
