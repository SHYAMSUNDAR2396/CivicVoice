import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/complaint.dart';
import '../providers/complaint_provider.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/strings.dart';
import '../widgets/async_view.dart';
import '../widgets/status_chip.dart';

const _filters = {
  null: 'All',
  'NEW': 'New',
  'ASSIGNED': 'Assigned',
  'IN_PROGRESS': 'In Progress',
  'RESOLVED': 'Resolved',
};

/// English only.
class OfficialDashboardScreen extends StatefulWidget {
  const OfficialDashboardScreen({super.key});

  @override
  State<OfficialDashboardScreen> createState() => _OfficialDashboardScreenState();
}

class _OfficialDashboardScreenState extends State<OfficialDashboardScreen> {
  String? _filter; // null = All

  @override
  void initState() {
    super.initState();
    Future.microtask(_load); // notifying during build is not allowed
  }

  Future<void> _load() async {
    if (mounted) await context.read<OfficialProvider>().loadDashboard();
  }

  Future<void> _open(int id) async {
    await context.push('/official/complaints/$id');
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OfficialProvider>();
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Dashboard'),
        actions: [
          TextButton(
            onPressed: () => context.go('/'),
            style: TextButton.styleFrom(
              foregroundColor: onNavyAccent,
              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            child: const Text('Switch role'),
          ),
        ],
      ),
      body: SafeArea(
        child: AsyncView(
          hasData: p.complaints != null && p.stats != null,
          error: p.listError,
          onRetry: _load,
          child: () {
            final items = [
              for (final c in p.complaints!)
                if (_filter == null || c.status == _filter) c,
            ];
            return RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  _stats(p.stats!),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: Wrap(
                      spacing: 8,
                      children: [for (final f in _filters.entries) _chip(f.key, f.value)],
                    ),
                  ),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 40, 16, 0),
                      child: Text(
                        _filter == null ? 'No complaints yet.' : 'No complaints with this status.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  for (final c in items)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: _ComplaintCard(c, () => _open(c.id)),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _stats(Map<String, int> stats) => Container(
    color: navy,
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          for (final (key, label) in const [
            ('total', 'Total'),
            ('new', 'New'),
            ('in_progress', 'In progress'),
            ('resolved', 'Resolved'),
          ])
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: navyLight, borderRadius: BorderRadius.circular(12)),
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${stats[key] ?? '-'}',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(label, style: const TextStyle(fontSize: 12, color: onNavy)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _chip(String? status, String label) {
    final selected = _filter == status;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = status),
      showCheckmark: false,
      selectedColor: navy,
      backgroundColor: Colors.white,
      side: const BorderSide(color: navy),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: selected ? Colors.white : navy),
    );
  }
}

class _ComplaintCard extends StatelessWidget {
  const _ComplaintCard(this.c, this.onTap);
  final Complaint c;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final high = c.priority == 'High';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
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
                  StatusChip(c.status, lang: officialLang),
                ],
              ),
              Text(c.category, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      c.location ?? '-',
                      style: const TextStyle(fontSize: 15, color: secondaryText),
                    ),
                  ),
                  Text(
                    high ? 'High priority' : c.priority,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: high ? alert : muted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
