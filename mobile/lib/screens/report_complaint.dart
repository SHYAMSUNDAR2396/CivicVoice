import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/complaint_provider.dart';
import '../theme.dart';
import '../utils/strings.dart';
import '../widgets/async_view.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';

class ReportComplaintScreen extends StatefulWidget {
  const ReportComplaintScreen({super.key});

  @override
  State<ReportComplaintScreen> createState() => _ReportComplaintScreenState();
}

class _ReportComplaintScreenState extends State<ReportComplaintScreen> {
  final _text = TextEditingController();
  bool _busy = false, _tooShort = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_busy) return;
    // trim() is for validation only: the transcript is sent exactly as written.
    final tooShort = _text.text.trim().length < 10;
    setState(() {
      _tooShort = tooShort;
      _error = null;
      _busy = !tooShort;
    });
    if (tooShort) return;
    final error = await context.read<ComplaintProvider>().analyze(_text.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error == null) context.go('/citizen/report/review');
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: teal, width: 2),
    );
    return Scaffold(
      appBar: AppBar(title: Text(context.t('report'))),
      body: ScreenBody(
        top: [
          Text(context.t('report_label'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFE2F4F2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                const Icon(Icons.info_outline, size: 22, color: Color(0xFF07514E)),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: context.t('hint_pre')),
                        TextSpan(
                          text: context.t('hint_bubble'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: context.t('hint_post')),
                      ],
                    ),
                    style: const TextStyle(fontSize: 15, height: 1.5, color: Color(0xFF07514E)),
                  ),
                ),
              ],
            ),
          ),
          TextField(
            controller: _text,
            autofocus: true,
            minLines: 8,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            style: const TextStyle(fontSize: 19, height: 1.6, color: navy),
            decoration: InputDecoration(
              hintText: context.t('report_example'),
              hintMaxLines: 5,
              errorText: _tooShort ? context.t('too_short') : null,
              errorMaxLines: 3,
              contentPadding: const EdgeInsets.all(18),
              enabledBorder: border,
              focusedBorder: border,
            ),
          ),
          Text(context.t('report_note'), style: const TextStyle(fontSize: 14, color: muted)),
          if (_error != null) ErrorText(_error!),
          PrimaryButton(
            label: context.t('continue'),
            icon: Icons.arrow_forward,
            loading: _busy,
            onPressed: _continue,
          ),
        ],
      ),
    );
  }
}
