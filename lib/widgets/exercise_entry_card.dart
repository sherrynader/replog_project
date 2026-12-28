import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/exercise.dart';
import '../models/workout_exercise.dart';
import '../screens/workouts/exercise_entry.dart';
import 'app_card.dart';
import 'number_input.dart';

/// One exercise in the workout form: its name, a remove button and three
/// number fields.
class ExerciseEntryCard extends StatelessWidget {
  const ExerciseEntryCard({
    super.key,
    required this.entry,
    required this.onRemove,
  });

  final ExerciseEntry entry;
  final VoidCallback? onRemove;

  String? _checkWholeNumber(String? value, String name) {
    final number = int.tryParse(value ?? '');
    if (number == null || number <= 0) return '$name: above 0';
    return null;
  }

  String? _checkWeight(String? value) {
    final number = double.tryParse(value ?? '');
    if (number == null || number < 0) return 'Kg: 0 or more';
    if (number > maxWeightKg) return 'Kg: too high';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.exerciseName, style: textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      muscleGroupLabel(entry.muscleGroup),
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRemove,
                tooltip: 'Remove ${entry.exerciseName}',
                icon: const Icon(Icons.close_rounded, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: NumberInput(
                  controller: entry.setsController,
                  label: 'sets',
                  validator: (value) => _checkWholeNumber(value, 'Sets'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: NumberInput(
                  controller: entry.repsController,
                  label: 'reps',
                  validator: (value) => _checkWholeNumber(value, 'Reps'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: NumberInput(
                  controller: entry.weightController,
                  label: 'kg',
                  allowDecimal: true,
                  validator: _checkWeight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
