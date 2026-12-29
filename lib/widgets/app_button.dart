import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// The app's wide button. The main one is orange, the second one is ink,
/// or white in dark mode.
/// It cannot be tapped while [isLoading] is true or [onPressed] is null.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isSecondary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSecondary;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = isSecondary ? colors.onSurface : AppColors.orange;
    final foreground = isSecondary ? colors.surface : AppColors.ink;

    return FilledButton(
      // A null onPressed turns the button off.
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        // While saving, keep the normal colour so the spinner is easy to see.
        disabledBackgroundColor: isLoading ? background : null,
        textStyle: Theme.of(context).textTheme.labelLarge,
        // Full width and at least 56 high.
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: isLoading
          ? SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(
                color: foreground,
                strokeWidth: 3,
                semanticsLabel: '$label, please wait',
              ),
            )
          : Text(label, textAlign: TextAlign.center),
    );
  }
}
