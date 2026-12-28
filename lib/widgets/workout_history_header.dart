import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_dates.dart';
import '../models/workout.dart';
import 'top_header.dart';

/// The navy block on the Workouts tab with this week's two numbers.
class WorkoutHistoryHeader extends StatelessWidget {
  const WorkoutHistoryHeader({super.key, required this.workouts});

  final List<Workout> workouts;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    int workoutCount = 0;
    int totalMinutes = 0;
    for (final workout in workouts) {
      if (isThisWeek(workout.workoutDate)) {
        workoutCount++;
        totalMinutes += workout.durationMin;
      }
    }

    // Makes the header taller when the user chose a larger font size
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

    return TopHeader(
      color: AppColors.ink,
      laneColor: AppColors.inkLane,
      height: 224 * textScale,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Workouts',
            style: textTheme.displaySmall?.copyWith(color: AppColors.surface),
          ),
          const SizedBox(height: 24),
          // Made smaller if the numbers are too wide for a small phone
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                _buildNumber(textTheme, '$workoutCount', 'this week'),
                const SizedBox(width: 32),
                _buildNumber(textTheme, '$totalMinutes', 'minutes'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumber(TextTheme textTheme, String number, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: textTheme.displaySmall?.copyWith(color: AppColors.surface),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.blueTint),
        ),
      ],
    );
  }
}
