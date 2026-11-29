import 'package:flutter/material.dart';

import '../models/complaint_update.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/strings.dart';
import 'status_chip.dart';

const _dots = {
  'NEW': Color(0xFF1D5FA8),
  'ASSIGNED': Color(0xFF5B4BB7),
  'IN_PROGRESS': Color(0xFFB7791F),
  'RESOLVED': success,
  'CITIZEN_VERIFIED': navy,
};

/// Newest first. [updates] arrive oldest first from the API.
class HistoryTimeline extends StatelessWidget {
  const HistoryTimeline(this.updates, {super.key, this.lang = 'en'});
  final List<ComplaintUpdate> updates;
  final String lang;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 14,
    children: [
      for (final u in updates.reversed)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Icon(Icons.circle, size: 14, color: _dots[u.newStatus] ?? muted),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    statusLabel(u.newStatus, lang),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    [
                      fmtDateTime(u.createdAt),
                      if (u.remarks?.isNotEmpty ?? false) trRemark(lang, u.remarks!),
                    ].join(' · '),
                    style: const TextStyle(fontSize: 14, color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
    ],
  );
}
