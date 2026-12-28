import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import 'header_back_button.dart';
import 'top_header.dart';

/// The teal block with a back button and a title, on the activity form and
/// both goal screens.
class ActivityPageHeader extends StatelessWidget {
  const ActivityPageHeader({
    super.key,
    required this.title,
    required this.onBack,
  });

  final String title;

  /// Null turns the button off while something is being saved.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Makes the header taller when the user chose a larger font size
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

    return TopHeader(
      color: AppColors.teal,
      laneColor: AppColors.tealLane,
      height: 140 + 48 * textScale,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          HeaderBackButton(onPressed: onBack),
          // Shrinks the title when it is too wide for one line
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: textTheme.displaySmall?.copyWith(color: AppColors.surface),
            ),
          ),
        ],
      ),
    );
  }
}
