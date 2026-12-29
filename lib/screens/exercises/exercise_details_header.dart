import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/exercise.dart';
import '../../widgets/header_back_button.dart';
import 'exercise_photo.dart';
import 'favorite_button.dart';

/// The top of the details screen: a large photo with the name on it.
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
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Back layer: the photo that flies here from the list.
            ExercisePhoto(exercise: exercise),
            // Middle layer: darker at the top for the status bar, and dark
            // at the bottom so the white name is easy to read.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.3, 0.65],
                  colors: [
                    AppColors.ink.withValues(alpha: 0.5),
                    AppColors.ink.withValues(alpha: 0),
                    AppColors.ink.withValues(alpha: 0.9),
                  ],
                ),
              ),
            ),
            // Front layer: the back button, the name and the heart.
            // 60 at the bottom is room for the cards that cover the edge.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 52, 20, 60),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HeaderBackButton(onPressed: onBack),
                  Expanded(child: _buildName(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildName(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        Expanded(
          child: Text(
            exercise.name,
            style: textTheme.displaySmall?.copyWith(
              color: AppColors.surface,
              height: 1,
            ),
          ),
        ),
        FavoriteButton(exerciseId: exercise.id!),
      ],
    );
  }
}
