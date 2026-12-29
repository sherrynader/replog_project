import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/exercise.dart';
import '../../widgets/app_card.dart';
import 'muscle_style.dart';

/// One exercise in the picker. The whole card is a button that chooses it.
class ExercisePickerRow extends StatelessWidget {
  const ExercisePickerRow({
    super.key,
    required this.exercise,
    required this.onTap,
  });

  final Exercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // For example "Legs, Barbell", or only "Legs" without equipment.
    final muscle = muscleGroupLabel(exercise.muscleGroup);
    final details = exercise.equipment.isEmpty
        ? muscle
        : '$muscle, ${exercise.equipment}';

    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: 16,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: muscleColor(exercise.muscleGroup),
            child: Icon(muscleIcon(exercise.muscleGroup), color: AppColors.ink),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exercise.name, style: textTheme.titleLarge),
                Text(
                  details,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.add_circle_rounded,
            color: Theme.of(context).colorScheme.primary,
            size: 28,
          ),
        ],
      ),
    );
  }
}
