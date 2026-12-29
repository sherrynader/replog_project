import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/workout.dart';
import '../screens/exercises/muscle_style.dart';
import 'app_card.dart';

const List<String> _dayNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// One workout in the history: a date tile, the title and an icon.
class WorkoutCard extends StatelessWidget {
  const WorkoutCard({super.key, required this.workout, required this.onTap});

  final Workout workout;
  final VoidCallback onTap;

  /// The first exercise decides the colour and icon of the card.
  String get _mainMuscle {
    if (workout.exercises.isEmpty) return '';
    return workout.exercises.first.muscleGroup;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final count = workout.exercises.length;
    final exerciseText = count == 1 ? '1 exercise' : '$count exercises';

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          // Date tile
          Container(
            width: 56,
            constraints: const BoxConstraints(minHeight: 60),
            decoration: BoxDecoration(
              color: muscleColor(_mainMuscle),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${workout.workoutDate.day}',
                  style: textTheme.titleLarge?.copyWith(color: AppColors.ink),
                ),
                Text(
                  _dayNames[workout.workoutDate.weekday - 1],
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.ink),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Title and details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workout.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  workout.isPlanned
                      ? 'Ready to start, $exerciseText'
                      : '${workout.durationMin} min, $exerciseText',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            workout.isPlanned
                ? Icons.play_circle_rounded
                : muscleIcon(_mainMuscle),
            size: 30,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ],
      ),
    );
  }
}
