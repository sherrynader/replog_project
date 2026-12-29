import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../core/app_dates.dart';
import '../../models/workout_exercise.dart';
import '../../notifiers/workouts_notifier.dart';
import 'exercise_record.dart';

/// The dark card with the user's own numbers for one exercise.
/// The numbers come from the saved workouts, so nothing extra is stored.
class ExerciseRecordCard extends ConsumerWidget {
  const ExerciseRecordCard({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final workouts = ref.watch(workoutsProvider).items;
    final record = findRecord(workouts, exerciseId);
    final lastDate = record.lastDate;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            spacing: 8,
            children: [
              const Icon(Icons.emoji_events_rounded, color: AppColors.orange),
              Expanded(
                child: Text(
                  'Your record',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.surface,
                  ),
                ),
              ),
            ],
          ),
          if (lastDate == null)
            Text(
              'Do this exercise in a workout to see your numbers here.',
              style: textTheme.bodyLarge?.copyWith(color: AppColors.surface),
            )
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                // Exercises without a weight, such as Plank, have no best.
                if (record.bestKg > 0)
                  _buildNumber(
                    textTheme,
                    '${formatNumber(record.bestKg)} kg',
                    'Best weight',
                  ),
                _buildNumber(
                  textTheme,
                  '${record.timesDone}',
                  record.timesDone == 1 ? 'Workout' : 'Workouts',
                ),
              ],
            ),
            Text(
              'Last time: ${formatDate(lastDate)}',
              style: textTheme.bodyMedium?.copyWith(color: AppColors.surface),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNumber(TextTheme textTheme, String number, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Shrinks a number that is too wide for its half of the card.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              number,
              style: textTheme.displaySmall?.copyWith(color: AppColors.surface),
            ),
          ),
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.surface),
          ),
        ],
      ),
    );
  }
}
