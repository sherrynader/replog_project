import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/exercise.dart';
import 'muscle_style.dart';

/// One coloured box in the exercise grid.
class ExerciseTile extends StatelessWidget {
  const ExerciseTile({super.key, required this.exercise, required this.onTap});

  final Exercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: muscleColor(exercise.muscleGroup),
      borderRadius: BorderRadius.circular(24),
      // Cuts off the part of the icon outside the round corner.
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            // Back layer: a large faded icon, partly outside the corner.
            Positioned(
              right: -20,
              bottom: -20,
              child: Opacity(
                opacity: 0.12,
                // Hero moves the icon to the details screen when it opens.
                child: Hero(
                  tag: 'exercise-icon-${exercise.id}',
                  child: Icon(
                    muscleIcon(exercise.muscleGroup),
                    size: 104,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
            // Front layer: the name at the top, the muscle at the bottom.
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Flexible lets a long name shrink instead of overflowing.
                    Flexible(
                      child: Text(
                        exercise.name,
                        style: textTheme.titleLarge,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      muscleGroupLabel(exercise.muscleGroup),
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
