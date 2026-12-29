import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/goal_progress.dart';
import '../models/goal.dart';

/// One goal as a label, the progress in words and a bar.
class GoalBar extends StatelessWidget {
  const GoalBar({super.key, required this.progress});

  final GoalProgress progress;

  /// The bar and the lighter track behind it.
  (Color, Color) get _colors {
    switch (progress.goal.type) {
      case GoalType.weeklyWorkouts:
        return (AppColors.orange, AppColors.orangeTint);
      case GoalType.weeklyActiveMinutes:
        return (AppColors.blue, AppColors.blueTint);
      case GoalType.dailyWater:
      case GoalType.targetWeight:
        return (AppColors.teal, AppColors.tealTint);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (color, trackColor) = _colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Wrap moves the progress to a new line when both do not fit
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          children: [
            Text(progress.goal.type.label, style: textTheme.bodyMedium),
            Text(
              progress.text,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Screen readers already hear the progress in words
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: progress.share,
            color: color,
            backgroundColor: trackColor,
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ],
    );
  }
}
