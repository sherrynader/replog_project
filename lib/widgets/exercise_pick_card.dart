import 'package:flutter/material.dart';

import '../core/progress_stats.dart';
import '../models/workout_exercise.dart';
import 'app_card.dart';

/// One suggested exercise, with a note on how its weight was chosen.
class ExercisePickCard extends StatelessWidget {
  const ExercisePickCard({
    super.key,
    required this.pick,
    required this.last,
    this.isHold = false,
    this.onSwap,
  });

  final WorkoutExercise pick;

  /// The same exercise the latest time it was done, or null if never.
  final WorkoutExercise? last;

  /// A hold such as a plank is kept still instead of counted.
  final bool isHold;

  /// Shows a Swap button. Null when there is no other exercise to offer.
  final VoidCallback? onSwap;

  String get _note {
    final before = last;
    if (before == null) {
      return isHold
          ? 'New: stop when your form slips'
          : 'New: pick a weight you can control';
    }
    if (pick.weightKg > before.weightKg) {
      return '${formatKg(pick.weightKg - before.weightKg)} kg since last time';
    }
    if (!isHold && pick.reps > before.reps) {
      return before.weightKg == 0
          ? 'More reps than last time'
          : 'Same weight, more reps';
    }
    return before.weightKg == 0 ? 'No added weight' : 'Same as last time';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final isMore = last != null && pick.weightKg > last!.weightKg;
    // Without added weight there is nothing to show
    final weight = pick.weightKg == 0 ? '' : ', ${formatKg(pick.weightKg)} kg';
    final amount = isHold
        ? '${pick.sets} holds, as long as your form is good'
        : '${pick.sets} sets of ${pick.reps} reps';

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
          Text('$amount$weight', style: muted),
          const SizedBox(height: 4),
          // An arrow marks a heavier weight
          Row(
            children: [
              if (isMore) ...[
                Icon(
                  Icons.arrow_upward_rounded,
                  size: 16,
                  color: Theme.of(context).colorScheme.tertiary,
                ),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  _note,
                  style: isMore
                      ? textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.tertiary,
                        )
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
