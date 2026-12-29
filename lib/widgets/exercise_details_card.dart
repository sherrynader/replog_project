import 'package:flutter/material.dart';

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
              _buildNumber(context, '${exercise.sets}', 'sets'),
              const SizedBox(width: 8),
              _buildNumber(context, '${exercise.reps}', 'reps'),
              const SizedBox(width: 8),
              _buildNumber(context, exercise.weightText, 'kg'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumber(BuildContext context, String number, String label) {
    final textTheme = Theme.of(context).textTheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(number, style: textTheme.titleLarge),
            Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
