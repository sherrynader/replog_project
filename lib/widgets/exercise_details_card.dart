import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/workout_exercise.dart';
import 'app_card.dart';
import 'exercise_card_title.dart';
import 'exercise_demo.dart';

/// One exercise on the details screen, with its demonstration, sets, reps and weight.
class ExerciseDetailsCard extends StatelessWidget {
  const ExerciseDetailsCard({super.key, required this.exercise});

  final WorkoutExercise exercise;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExerciseCardTitle(
            exerciseId: exercise.exerciseId,
            name: exercise.exerciseName,
            muscleGroup: exercise.muscleGroup,
          ),
          ExerciseDemo(exerciseId: exercise.exerciseId, startsOpen: true),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildNumber(textTheme, '${exercise.sets}', 'sets'),
              const SizedBox(width: 8),
              _buildNumber(textTheme, '${exercise.reps}', 'reps'),
              const SizedBox(width: 8),
              _buildNumber(textTheme, exercise.weightText, 'kg'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumber(TextTheme textTheme, String number, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(number, style: textTheme.titleLarge),
            Text(
              label,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
