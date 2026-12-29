import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/live_workout.dart';
import '../models/workout_exercise.dart';
import 'app_card.dart';
import 'exercise_card_title.dart';
import 'number_stepper.dart';

/// One exercise of the running workout: a circle for each set, the reps and
/// weight that can be changed, and a button to skip it.
class LiveExerciseCard extends StatelessWidget {
  const LiveExerciseCard({
    super.key,
    required this.exercise,
    required this.onChange,
  });

  final LiveExercise exercise;

  /// Called with the change to make, so the screen can do it in setState.
  final void Function(VoidCallback change) onChange;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final plan = exercise.plan;
    final weight = plan.weightKg == 0 ? '' : ', ${plan.weightText} kg';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExerciseCardTitle(
            exerciseId: plan.exerciseId,
            name: plan.exerciseName,
            muscleGroup: plan.muscleGroup,
          ),
          const SizedBox(height: 12),
          Text(
            exercise.isSkipped
                ? 'Skipped'
                : 'Plan: ${plan.sets} sets of ${plan.reps} reps$weight',
            style: textTheme.bodyMedium,
          ),
          if (!exercise.isSkipped) ...[
            const SizedBox(height: 12),
            _buildSets(context),
            const SizedBox(height: 12),
            _buildReps(),
            const SizedBox(height: 8),
            _buildWeight(),
          ],
          TextButton(
            onPressed: () =>
                onChange(() => exercise.isSkipped = !exercise.isSkipped),
            child: Text(
              exercise.isSkipped ? 'Do it after all' : 'Skip this exercise',
            ),
          ),
        ],
      ),
    );
  }

  /// One circle for each set. Tapping it marks this set and those before it.
  Widget _buildSets(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (int number = 1; number <= exercise.plan.sets; number++)
          _buildSet(context, number, number <= exercise.doneSets),
      ],
    );
  }

  Widget _buildSet(BuildContext context, int number, bool isDone) {
    return IconButton(
      onPressed: () => onChange(() => exercise.tapSet(number)),
      tooltip: 'Set $number',
      isSelected: isDone,
      style: IconButton.styleFrom(
        fixedSize: const Size(52, 52),
        backgroundColor: isDone
            ? AppColors.orange
            : Theme.of(context).scaffoldBackgroundColor,
      ),
      icon: isDone
          ? const Icon(Icons.check_rounded, color: AppColors.ink)
          : FittedBox(
              child: Text(
                '$number',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
    );
  }

  Widget _buildReps() {
    final reps = exercise.reps;

    return NumberStepper(
      label: 'reps',
      text: '$reps',
      onMinus: reps > 1 ? () => onChange(() => exercise.reps--) : null,
      onPlus: reps < 100 ? () => onChange(() => exercise.reps++) : null,
    );
  }

  Widget _buildWeight() {
    const step = 2.5; // the usual step between gym weights
    final weight = exercise.weightKg;

    return NumberStepper(
      label: 'kg',
      text: formatNumber(weight),
      onMinus: weight > 0
          ? () => onChange(
              () => exercise.weightKg = weight < step ? 0 : weight - step,
            )
          : null,
      onPlus: weight + step <= maxWeightKg
          ? () => onChange(() => exercise.weightKg = weight + step)
          : null,
    );
  }
}
