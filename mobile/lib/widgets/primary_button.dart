import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.onPressed,
    this.loading = false,
  });
  final String label;
  final IconData? icon; // trailing
  final Color? color;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) => ElevatedButton(
    style: color == null ? null : ElevatedButton.styleFrom(backgroundColor: color),
    onPressed: loading ? null : onPressed,
    child: loading
        ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 3))
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(child: Text(label, textAlign: TextAlign.center)),
              if (icon != null) ...[const SizedBox(width: 10), Icon(icon)],
            ],
          ),
  );
}
