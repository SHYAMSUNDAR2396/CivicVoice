import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';
import '../utils/strings.dart';
import '../widgets/screen_body.dart';

/// Bilingual by design: shown before a language is picked.
class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: navy,
      body: ScreenBody(
        padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
        top: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: brandTeal, borderRadius: BorderRadius.circular(18)),
              child: const Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 36, color: Colors.white),
                  Padding(
                    padding: EdgeInsets.only(bottom: 3),
                    child: Icon(Icons.graphic_eq, size: 18, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          const Text(
            'CivicVoice',
            style: TextStyle(fontSize: 38, fontWeight: FontWeight.w700, color: Colors.white),
          ),
          Text(tr('en', 'role_desc'), style: const TextStyle(fontSize: 19, height: 1.5, color: onNavy)),
          Text(tr('ta', 'role_desc'), style: const TextStyle(fontSize: 16, height: 1.7, color: onNavyMuted)),
        ],
        bottom: [
          Text(
            tr('en', 'continue_as').toUpperCase(),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: Color(0xFF9FB3CC),
            ),
          ),
          const _RoleCard(role: 'citizen', icon: Icons.person_outline, light: true),
          const _RoleCard(role: 'official', icon: Icons.account_balance_outlined, light: false),
          Text(
            tr('en', 'demo_mode'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Color(0xFF9FB3CC)),
          ),
        ],
      ),
    ),
  );
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.role, required this.icon, required this.light});
  final String role; // also the route and string key
  final IconData icon;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final fg = light ? navy : Colors.white;
    final accent = light ? teal : onNavyAccent;
    return Material(
      color: light ? Colors.white : navyLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: light ? BorderSide.none : const BorderSide(color: Color(0xFF2B4D7A)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/$role'),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            spacing: 16,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: light ? const Color(0xFFD9F2EF) : navy,
                child: Icon(icon, size: 28, color: accent),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('en', role),
                      style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: fg),
                    ),
                    Text(
                      '${tr('ta', role)} · ${tr('en', '${role}_sub')}',
                      style: TextStyle(fontSize: 15, color: light ? muted : onNavyMuted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
