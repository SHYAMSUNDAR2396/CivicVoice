import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../providers/complaint_provider.dart';
import '../utils/strings.dart';
import '../widgets/async_view.dart';
import '../widgets/info_row.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';

class ConfirmScreen extends StatefulWidget {
  const ConfirmScreen({super.key});

  @override
  State<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends State<ConfirmScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    if (_busy) return; // a second tap can land before the button is disabled
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await context.read<ComplaintProvider>().submit(context.read<AppState>().responseLanguage);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error == null) context.go('/citizen/success');
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.read<ComplaintProvider>();
    final a = draft.analysis!;
    final rows = [
      InfoRow(context.t('category'), context.t(a.category), bold: true),
      InfoRow(
        context.t('description'),
        draft.description.isEmpty ? a.normalisedDescription : draft.description,
      ),
      InfoRow(context.t('location'), draft.location, bold: true),
      if (a.duration != null)
        InfoRow(context.t('duration'), trDuration(context.read<AppState>().responseLanguage, a.duration!)),
      InfoRow(context.t('department'), context.t(a.department)),
      InfoRow(context.t('replies_in'), context.t('lang_name')),
    ];

    // No leaving mid-submit, or the citizen never sees the reference number.
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(context.t('confirm_title'))),
        body: ScreenBody(
          top: [
            Text(context.t('check_before')),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < rows.length; i++) ...[
                      if (i > 0) const Divider(height: 1, color: Color(0xFFE6EAF0)),
                      Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: rows[i]),
                    ],
                  ],
                ),
              ),
            ),
          ],
          bottom: [
            if (_error != null) ErrorText(_error!),
            PrimaryButton(label: context.t('submit'), loading: _busy, onPressed: _submit),
            OutlinedButton(
              onPressed: _busy ? null : () => context.pop(),
              child: Text(context.t('change_details')),
            ),
          ],
        ),
      ),
    );
  }
}
