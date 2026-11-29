import 'package:flutter/material.dart';

import '../theme.dart';
import '../utils/strings.dart';

const _colors = {
  // background, text
  'NEW': (Color(0xFFDCEBFB), Color(0xFF134A87)),
  'ASSIGNED': (Color(0xFFE9E5FA), Color(0xFF3F2F99)),
  'IN_PROGRESS': (Color(0xFFFDEFD3), Color(0xFF7A4B00)),
  'RESOLVED': (Color(0xFFDDF3E4), success),
  'CITIZEN_VERIFIED': (navy, Colors.white),
};

/// Label in [lang] (English by default, so official screens stay English).
String statusLabel(String status, [String lang = 'en']) => tr(lang, 'st_$status');

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key, this.lang = 'en'});
  final String status, lang;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors[status] ?? (Colors.grey.shade200, navy);
    return Container(
      // It sits beside other text in rows: long Tamil labels must wrap.
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width / 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(
        statusLabel(status, lang),
        style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w700),
      ),
    );
  }
}
