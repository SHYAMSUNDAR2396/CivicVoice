import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../providers/complaint_provider.dart';
import '../theme.dart';
import '../utils/strings.dart';
import '../widgets/info_row.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';

class ReviewDetailsScreen extends StatefulWidget {
  const ReviewDetailsScreen({super.key});

  @override
  State<ReviewDetailsScreen> createState() => _ReviewDetailsScreenState();
}

class _ReviewDetailsScreenState extends State<ReviewDetailsScreen> {
  late final _draft = context.read<ComplaintProvider>();
  late final _location = TextEditingController(text: _draft.location);
  late final _description = TextEditingController(text: _draft.description);
  bool _locationError = false;

  @override
  void dispose() {
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  void _continue() {
    final missing = _location.text.trim().isEmpty;
    setState(() => _locationError = missing);
    if (missing) return;
    _draft.setReview(_location.text, _description.text);
    context.go('/citizen/report/review/confirm');
  }

  @override
  Widget build(BuildContext context) {
    final a = _draft.analysis!;
    final missing = a.location == null;
    const label = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
    final locationField = TextField(
      controller: _location,
      style: const TextStyle(fontSize: 18),
      onChanged: (_) {
        if (_locationError) setState(() => _locationError = false);
      },
      decoration: InputDecoration(
        hintText: context.t('where_hint'),
        errorText: _locationError ? context.t('where_req') : null,
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.t('review_title'))),
      body: ScreenBody(
        top: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [
                  Text(
                    context.t(a.category),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Expanded(child: InfoRow(context.t('department'), context.t(a.department), bold: true)),
                      Expanded(
                        child: InfoRow(
                          context.t('duration'),
                          a.duration == null
                              ? '—'
                              : trDuration(context.watch<AppState>().responseLanguage, a.duration!),
                          bold: true,
                        ),
                      ),
                      Expanded(
                        child: InfoRow(
                          context.t('priority'),
                          context.t(a.priority),
                          bold: true,
                          color: a.priority == 'High' ? alert : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (missing)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF6E5),
                border: Border.all(color: const Color(0xFFB7791F), width: 2),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Text(context.t('where'), style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    context.t('where_missing'),
                    style: const TextStyle(fontSize: 15, color: Color(0xFF6B4A0E)),
                  ),
                  locationField,
                ],
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text(context.t('location'), style: label),
                locationField,
              ],
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text.rich(
                TextSpan(
                  style: label,
                  children: [
                    TextSpan(text: '${context.t('description')} '),
                    TextSpan(
                      text: context.t('can_edit'),
                      style: const TextStyle(fontWeight: FontWeight.w400, color: muted),
                    ),
                  ],
                ),
              ),
              TextField(controller: _description, minLines: 3, maxLines: null),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFE9EDF2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(
                  context.t('original'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: secondaryText),
                ),
                Text('“${_draft.transcript}”', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
        bottom: [PrimaryButton(label: context.t('continue'), onPressed: _continue)],
      ),
    );
  }
}
