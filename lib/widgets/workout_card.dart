import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/workout.dart';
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

  Color get _tileColor {
    switch (_mainMuscle) {
      case 'back':
        return AppColors.tealTint;
      case 'legs':
        return AppColors.orangeTint;
      case 'core':
        return AppColors.purpleTint;
      case 'shoulders':
      case 'arms':
        return AppColors.yellowTint;
      default:
        return AppColors.blueTint;
    }
  }

  IconData get _icon {
    switch (_mainMuscle) {
      case 'back':
        return Icons.rowing_rounded;
      case 'legs':
        return Icons.accessibility_rounded;
      case 'core':
        return Icons.self_improvement_rounded;
      case 'shoulders':
        return Icons.sports_martial_arts_rounded;
      default:
        return Icons.fitness_center_rounded;
    }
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
              color: _tileColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${workout.workoutDate.day}', style: textTheme.titleLarge),
                Text(
                  _dayNames[workout.workoutDate.weekday - 1],
                  style: textTheme.bodyMedium,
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
                  '${workout.durationMin} min, $exerciseText',
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(_icon, size: 30, color: AppColors.ink),
        ],
      ),
    );
  }
}
