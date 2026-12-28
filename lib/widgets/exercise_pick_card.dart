import 'package:flutter/material.dart';

import '../core/progress_stats.dart';
import '../models/workout_exercise.dart';
import '../screens/home/home_colors.dart';

/// One suggested exercise with its sets, reps and weight.
class ExercisePickCard extends StatelessWidget {
  const ExercisePickCard({super.key, required this.pick});

  final WorkoutExercise pick;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(pick.exerciseName, style: textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              '${pick.sets} sets of ${pick.reps} reps, '
              '${formatKg(pick.weightKg)} kg',
              style: textTheme.bodyMedium?.copyWith(color: HomeColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
