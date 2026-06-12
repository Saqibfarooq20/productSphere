import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';

class ErrorView extends StatelessWidget {
  final String  message;
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 72, color: cs.error),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
            FilledButton.icon(
              icon:    const Icon(Icons.refresh_rounded),
              label:   const Text(AppStrings.retry),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}