import 'package:flutter/material.dart';

import 'app_button.dart';

/// The orange button under a form, with the form's error above it.
/// While [isBusy], it shows a spinner and cannot be tapped again.
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.isBusy,
    required this.error,
    required this.onPressed,
  });

  final String label;
  final bool isBusy;
  final String? error;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            // liveRegion makes screen readers say the error when it appears
            child: Semantics(
              liveRegion: true,
              child: Text(
                error!,
                style: textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ),
        AppButton(label: label, isLoading: isBusy, onPressed: onPressed),
      ],
    );
  }
}
