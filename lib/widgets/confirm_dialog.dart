import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// Asks the user before something is deleted.
/// Returns true only when they tap the [confirmLabel] button.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final textTheme = Theme.of(context).textTheme;

  final answer = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title, style: textTheme.titleLarge),
      content: Text(message, style: textTheme.bodyLarge),
      actions: [
        // pop closes the dialog and sends the answer back.
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.ink,
            textStyle: textTheme.labelLarge,
          ),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.error,
            textStyle: textTheme.labelLarge,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );

  // The answer is null when the user taps outside, which means no.
  return answer ?? false;
}
