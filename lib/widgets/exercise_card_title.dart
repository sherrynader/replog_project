import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_colors.dart';
import '../models/exercise.dart';
import '../notifiers/exercises_notifier.dart';
import '../screens/exercises/muscle_style.dart';
import 'exercise_demo.dart';

/// The top of an exercise card: a coloured icon, the name, and a line such as
/// "Legs, barbell".
class ExerciseCardTitle extends ConsumerWidget {
  const ExerciseCardTitle({
    super.key,
    required this.exerciseId,
    required this.name,
    required this.muscleGroup,
  });

  final String? exerciseId;
  final String name;
  final String muscleGroup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final library = ref.watch(exercisesProvider).items;
    final equipment = findExercise(library, exerciseId)?.equipment ?? '';

    String details = muscleGroupLabel(muscleGroup);
    if (equipment.isNotEmpty) details += ', ${equipment.toLowerCase()}';

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: muscleColor(muscleGroup),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(muscleIcon(muscleGroup), color: AppColors.ink),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                details,
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
