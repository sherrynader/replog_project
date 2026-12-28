import 'dart:math';

import 'package:flutter/material.dart';

import '../core/progress_stats.dart';
import '../screens/home/home_colors.dart';

/// Workouts per week as bars. The last bar is this week, in orange.
/// Each bar is 20 high per workout, shrunk if a week would not fit.
class WeekBarChart extends StatelessWidget {
  const WeekBarChart({super.key, required this.weeks});

  final List<WeekStats> weeks;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final white = textTheme.bodyMedium?.copyWith(color: HomeColors.surface);
    final most = weeks.map((week) => week.workoutCount).fold(0, max);
    final step = most > 5 ? 100 / most : 20.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (index, week) in weeks.indexed)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${week.workoutCount}', style: white),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 4 + week.workoutCount * step,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: index == weeks.length - 1
                        ? HomeColors.orange
                        : HomeColors.blueLane,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  child: Text(
                    '${week.weekStart.day}/${week.weekStart.month}',
                    style: white,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
