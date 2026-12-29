import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/workout.dart';
import 'app_card.dart';

/// The first card on the details screen: the workout's totals and its notes.
class WorkoutSummaryCard extends StatelessWidget {
  const WorkoutSummaryCard({super.key, required this.workout});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final notes = workout.notes ?? '';
    final count = workout.exercises.length;

    int sets = 0;
    double lifted = 0;
    for (final exercise in workout.exercises) {
      sets += exercise.sets;
      lifted += exercise.sets * exercise.reps * exercise.weightKg;
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildTotal(
                textTheme,
                AppColors.blueTint,
                '$count',
                count == 1 ? 'exercise' : 'exercises',
              ),
              const SizedBox(width: 8),
              _buildTotal(
                textTheme,
                AppColors.tealTint,
                '$sets',
                sets == 1 ? 'set' : 'sets in total',
              ),
              const SizedBox(width: 8),
              _buildTotal(
                textTheme,
                AppColors.orangeTint,
                lifted.toStringAsFixed(0),
                workout.isPlanned ? 'kg to lift' : 'kg lifted',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Notes', style: textTheme.bodyLarge),
          const SizedBox(height: 4),
          Text(
            notes.isEmpty ? 'No notes for this workout.' : notes,
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotal(
    TextTheme textTheme,
    Color color,
    String number,
    String label,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        // Made smaller if the text is too wide for a small phone
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(
                number,
                style: textTheme.titleLarge?.copyWith(color: AppColors.ink),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
