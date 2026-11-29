import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../theme.dart';

/// Segmented toggle for the navy header.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    Widget option(String code, String label) {
      final selected = app.responseLanguage == code;
      return Semantics(
        selected: selected,
        child: TextButton(
          onPressed: () => app.setLanguage(code),
          style: TextButton.styleFrom(
            minimumSize: const Size(88, 44),
            backgroundColor: selected ? Colors.white : Colors.transparent,
            foregroundColor: selected ? navy : onNavy,
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
          ),
          child: Text(label),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: navyLight, borderRadius: BorderRadius.circular(14)),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [option('ta', 'தமிழ்'), option('en', 'English')],
      ),
    );
  }
}
