import 'package:flutter/material.dart';

import '../core/progress_stats.dart';
import '../models/workout_exercise.dart';
import '../screens/home/home_colors.dart';

/// One suggested exercise, with a note on how its weight was chosen.
class ExercisePickCard extends StatelessWidget {
  const ExercisePickCard({super.key, required this.pick, required this.last});

  final WorkoutExercise pick;

  /// The same exercise the latest time it was done, or null if never.
  final WorkoutExercise? last;

  String get _note {
    final before = last;
    if (before == null) return 'New: pick a weight you can control';
    if (before.weightKg == 0) return 'No added weight';
    if (pick.weightKg == before.weightKg) return 'Same as last time';
    return '${formatKg(pick.weightKg - before.weightKg)} kg since last time';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodyMedium?.copyWith(color: HomeColors.muted);
    final isMore = last != null && pick.weightKg > last!.weightKg;
    // A new exercise has no weight to show
    final weight = last == null ? '' : ', ${formatKg(pick.weightKg)} kg';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(pick.exerciseName, style: textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('${pick.sets} sets of ${pick.reps} reps$weight', style: muted),
            const SizedBox(height: 4),
            // An arrow marks a heavier weight
            Row(
              children: [
                if (isMore) ...[
                  const Icon(
                    Icons.arrow_upward_rounded,
                    size: 16,
                    color: HomeColors.teal,
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    _note,
                    style: isMore
                        ? textTheme.bodyMedium?.copyWith(color: HomeColors.teal)
                        : muted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
