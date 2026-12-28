import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/exercise.dart';
import '../../widgets/header_back_button.dart';
import '../../widgets/top_header.dart';
import 'favorite_button.dart';
import 'muscle_style.dart';

/// The coloured top of the details screen: back button, icon, name and heart.
class ExerciseDetailsHeader extends StatelessWidget {
  const ExerciseDetailsHeader({
    super.key,
    required this.exercise,
    required this.height,
    required this.onBack,
  });

  final Exercise exercise;
  final double height;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return TopHeader(
      color: muscleColor(exercise.muscleGroup),
      // See-through white circles, so they suit every muscle colour.
      laneColor: AppColors.surface.withValues(alpha: 0.45),
      height: height,
      child: Stack(
        children: [
          // Back layer: the large icon. Hero makes it fly here from the tile.
          Positioned(
            top: 8,
            right: 0,
            child: Hero(
              tag: 'exercise-icon-${exercise.id}',
              child: Icon(
                muscleIcon(exercise.muscleGroup),
                size: 120,
                color: AppColors.ink,
              ),
            ),
          ),
          // Front layer: the back button at the top, the name and the heart
          // at the bottom.
          Positioned.fill(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeaderBackButton(onPressed: onBack),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Text(
                          exercise.name,
                          style: Theme.of(context).textTheme.displaySmall
                              ?.copyWith(height: 1),
                        ),
                      ),
                      FavoriteButton(exerciseId: exercise.id!),
                    ],
                  ),
                ),
                // Room for the cards that cover the bottom edge.
                const SizedBox(height: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
