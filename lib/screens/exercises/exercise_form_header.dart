import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/header_back_button.dart';
import '../../widgets/top_header.dart';
import 'muscle_style.dart';

/// The top of the form. It takes the colour of the chosen muscle group.
class ExerciseFormHeader extends StatelessWidget {
  const ExerciseFormHeader({
    super.key,
    required this.title,
    required this.muscle,
    required this.onBack,
  });

  final String title;

  /// The chosen muscle group, or null when none is chosen yet.
  final String? muscle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final chosen = muscle;

    // Makes the header taller when the user chose a larger font size.
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

    return TopHeader(
      color: chosen == null ? AppColors.orange : muscleColor(chosen),
      laneColor: AppColors.surface.withValues(alpha: 0.3),
      height: 148 + 48 * textScale,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          HeaderBackButton(onPressed: onBack),
          // Shrinks the title when it is too wide for one line.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: Theme.of(context).textTheme.displaySmall
                  ?.copyWith(color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
