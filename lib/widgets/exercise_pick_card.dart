import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/progress_stats.dart';
import '../models/workout_exercise.dart';
import 'app_card.dart';

/// One suggested exercise, with a note on how its weight was chosen.
class ExercisePickCard extends StatelessWidget {
  const ExercisePickCard({
    super.key,
    required this.pick,
    required this.last,
    this.onSwap,
  });

  final WorkoutExercise pick;

  /// The same exercise the latest time it was done, or null if never.
  final WorkoutExercise? last;

  /// Shows a Swap button. Null when there is no other exercise to offer.
  final VoidCallback? onSwap;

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
    final muted = textTheme.bodyMedium?.copyWith(color: AppColors.muted);
    final isMore = last != null && pick.weightKg > last!.weightKg;
    // A new exercise has no weight to show
    final weight = last == null ? '' : ', ${formatKg(pick.weightKg)} kg';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(pick.exerciseName, style: textTheme.titleLarge),
              ),
              if (onSwap != null)
                TextButton.icon(
                  onPressed: onSwap,
                  icon: const Icon(Icons.swap_horiz_rounded),
                  // Says which exercise, for screen readers
                  label: Text(
                    'Swap',
                    semanticsLabel: 'Swap ${pick.exerciseName}',
                  ),
                ),
            ],
          ),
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
                  color: AppColors.teal,
                ),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  _note,
                  style: isMore
                      ? textTheme.bodyMedium?.copyWith(color: AppColors.teal)
                      : muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
