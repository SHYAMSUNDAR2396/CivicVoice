import 'package:flutter/material.dart';

import '../theme.dart';
import '../utils/strings.dart';

/// Loading / error with Retry until there is data. A failed refresh keeps the
/// old data and shows the error above it.
class AsyncView extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.hasData,
    required this.error,
    required this.onRetry,
    required this.child,
  });

  final bool hasData;
  final String? error;
  final VoidCallback onRetry;
  final Widget Function() child;

  @override
  Widget build(BuildContext context) {
    if (hasData) {
      final content = child();
      return Column(
        children: [
          if (error != null)
            Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 0), child: ErrorText(error!)),
          Expanded(child: content),
        ],
      );
    }
    if (error == null) return const Center(child: CircularProgressIndicator());
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.cloud_off, size: 64, color: muted),
            const SizedBox(height: 16),
            ErrorText(error!),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.t('retry')),
            ),
          ],
        ),
      ),
    );
  }
}

/// An error from ComplaintProvider.
class ErrorText extends StatelessWidget {
  const ErrorText(this.error, {super.key});
  final String error;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      context.t(error),
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 16, color: alert),
    ),
  );
}
