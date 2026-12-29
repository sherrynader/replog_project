import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/exercise.dart';
import 'exercise_photo.dart';
import 'favorite_button.dart';
import 'muscle_style.dart';

/// One card in the exercise grid: the photo above the name.
class ExerciseTile extends StatelessWidget {
  const ExerciseTile({super.key, required this.exercise, required this.onTap});

  final Exercise exercise;
  final VoidCallback onTap;

  /// The height of the photo. The rest of the card is for the text.
  static const double photoHeight = 112;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: muscleColor(exercise.muscleGroup),
      borderRadius: BorderRadius.circular(24),
      // Cuts off the corners of the photo.
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: photoHeight,
                child: ExercisePhoto(exercise: exercise),
              ),
              Expanded(child: _buildText(context)),
            ],
          ),
          // Above the photo, so the ripple of a tap covers the whole card.
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(onTap: onTap),
            ),
          ),
          Positioned(
            right: 4,
            top: 4,
            child: FavoriteButton(exerciseId: exercise.id!),
          ),
        ],
      ),
    );
  }

  Widget _buildText(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Flexible lets a long name shrink instead of overflowing.
          Flexible(
            child: Text(
              exercise.name,
              style: textTheme.titleLarge?.copyWith(color: AppColors.ink),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            spacing: 6,
            children: [
              Icon(
                muscleIcon(exercise.muscleGroup),
                size: 18,
                color: AppColors.ink,
              ),
              Expanded(
                child: Text(
                  muscleGroupLabel(exercise.muscleGroup),
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
