import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_dates.dart';
import '../models/workout.dart';
import 'header_back_button.dart';
import 'top_header.dart';

/// The navy block on the details screen: title, date and duration.
class WorkoutDetailsHeader extends StatelessWidget {
  const WorkoutDetailsHeader({
    super.key,
    required this.workout,
    required this.height,
    required this.onBack,
  });

  final Workout workout;
  final double height;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TopHeader(
      color: AppColors.ink,
      laneColor: AppColors.inkLane,
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HeaderBackButton(onPressed: onBack),
              const SizedBox(width: 12),
              Text(
                'Workout details',
                style: textTheme.bodyLarge?.copyWith(color: AppColors.blueTint),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            workout.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.displaySmall?.copyWith(color: AppColors.surface),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfo(
                textTheme,
                Icons.calendar_today_rounded,
                formatDate(workout.workoutDate),
              ),
              const SizedBox(width: 24),
              _buildInfo(
                textTheme,
                Icons.timer_rounded,
                workout.isPlanned
                    ? 'Ready to start'
                    : '${workout.durationMin} min',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfo(TextTheme textTheme, IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.surface),
        const SizedBox(width: 8),
        Text(
          text,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.surface),
        ),
      ],
    );
  }
}
