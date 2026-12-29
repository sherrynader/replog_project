import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/exercise.dart';
import 'muscle_style.dart';

/// The photo of an exercise. It fills the space it gets.
/// Without a photo or without internet, it shows the muscle colour and icon.
class ExercisePhoto extends StatelessWidget {
  const ExercisePhoto({super.key, required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final imageUrl = exercise.imageUrl;

    // Hero makes the photo fly from the list to the details screen.
    return Hero(
      tag: 'exercise-photo-${exercise.id}',
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: muscleColor(exercise.muscleGroup),
        child: imageUrl == null
            ? _buildIcon()
            : Image.network(
                '$imageUrl/0.jpg',
                fit: BoxFit.cover,
                cacheWidth: 800, // uses less memory than the full photo
                frameBuilder: _fadeIn,
                errorBuilder: (context, error, stackTrace) => _buildIcon(),
              ),
      ),
    );
  }

  Widget _buildIcon() {
    return Icon(
      muscleIcon(exercise.muscleGroup),
      size: 64,
      color: AppColors.ink,
    );
  }

  /// Makes the photo appear slowly when its download is finished.
  /// [frame] is null until there is something to draw.
  Widget _fadeIn(
    BuildContext context,
    Widget child,
    int? frame,
    bool wasLoadedAtOnce,
  ) {
    if (wasLoadedAtOnce) return child;
    return AnimatedOpacity(
      opacity: frame == null ? 0 : 1,
      duration: const Duration(milliseconds: 300),
      child: child,
    );
  }
}
