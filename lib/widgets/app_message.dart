import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// Shows a short message in the look of the app, at the bottom of the screen.
/// An error gets a red sign, and everything else an orange check.
/// With [isAboveAddButton] it leaves room for the round add button of a tab.
void showAppMessage(
  BuildContext context,
  String text, {
  bool isError = false,
  bool isAboveAddButton = false,
}) {
  final theme = Theme.of(context);

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar() // the newest message matters most
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        // The opposite of the cards, so it stands out in light and dark
        backgroundColor: theme.colorScheme.onSurface,
        elevation: 0,
        margin: EdgeInsets.fromLTRB(20, 0, 20, isAboveAddButton ? 88 : 12),
        padding: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: isError ? AppColors.error : AppColors.orange,
              child: Icon(
                isError ? Icons.priority_high_rounded : Icons.check_rounded,
                size: 20,
                color: isError ? AppColors.surface : AppColors.ink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.surface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}
