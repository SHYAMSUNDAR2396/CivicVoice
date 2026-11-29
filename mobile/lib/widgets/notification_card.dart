import 'package:flutter/material.dart';

import '../theme.dart';
import '../utils/strings.dart';

/// Navy card with the notification text and a replay/stop pill.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.message,
    required this.lang,
    required this.speaking,
    required this.noVoice,
    required this.onToggle,
  });

  final String message, lang;
  final bool speaking, noVoice;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(20)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        Text(
          message,
          style: const TextStyle(
            fontSize: 18,
            height: 1.75,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        ElevatedButton.icon(
          onPressed: onToggle,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(0, 48),
            backgroundColor: Colors.white,
            foregroundColor: navy,
            shape: const StadiumBorder(),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          icon: Icon(speaking ? Icons.stop : Icons.volume_up_outlined),
          label: Text(tr(lang, speaking ? 'stop' : 'replay')),
        ),
        if (noVoice)
          Semantics(
            liveRegion: true,
            child: Text(tr(lang, 'no_voice'), style: const TextStyle(fontSize: 14, color: onNavy)),
          ),
      ],
    ),
  );
}
