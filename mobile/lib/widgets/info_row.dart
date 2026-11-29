import 'package:flutter/material.dart';

import '../theme.dart';

class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.bold = false, this.color});
  final String label, value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 2,
    children: [
      Text(label, style: const TextStyle(fontSize: 13, color: muted)),
      Text(
        value,
        style: Theme.of(
          context,
        ).textTheme.bodyLarge!.copyWith(fontWeight: bold ? FontWeight.w600 : null, color: color),
      ),
    ],
  );
}
