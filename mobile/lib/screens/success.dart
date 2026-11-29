import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/complaint_provider.dart';
import '../theme.dart';
import '../utils/strings.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.read<ComplaintProvider>().submitted!;
    const note = TextStyle(fontSize: 17, height: 1.55, color: secondaryText);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: ScreenBody(
          padding: const EdgeInsets.fromLTRB(24, 72, 24, 28),
          top: [
            const Center(
              child: CircleAvatar(
                radius: 56,
                backgroundColor: teal,
                child: Icon(Icons.check, size: 64, color: Colors.white),
              ),
            ),
            Text(
              context.t('success_title'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(context.t('keep_number'), textAlign: TextAlign.center, style: note),
            CustomPaint(
              foregroundPainter: _DashedBorder(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
                decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(18)),
                child: Column(
                  spacing: 6,
                  children: [
                    Text(
                      context.t('your_number').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: muted,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SelectableText(
                        c.complaintNumber,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              context.t('sent_to').replaceFirst('{}', context.t(c.department)),
              textAlign: TextAlign.center,
              style: note,
            ),
          ],
          bottom: [
            PrimaryButton(
              label: context.t('view_status'),
              color: navy,
              onPressed: () => context.go('/citizen/complaints/${c.id}'),
            ),
            OutlinedButton(onPressed: () => context.go('/citizen'), child: Text(context.t('back_home'))),
          ],
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)));
    final paint = Paint()
      ..color = const Color(0xFF8795AA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 12) {
        canvas.drawPath(metric.extractPath(d, d + 7), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => false;
}
