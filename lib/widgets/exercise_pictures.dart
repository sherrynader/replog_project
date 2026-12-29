import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/exercise.dart';
import '../screens/exercises/muscle_style.dart';

/// Two photos of an exercise next to each other: how it starts and finishes.
/// An exercise from an admin can have one picture instead.
class ExercisePictures extends StatelessWidget {
  const ExercisePictures({
    super.key,
    required this.folderUrl,
    required this.muscleGroup,
  });

  /// The folder that holds the photos 0.jpg and 1.jpg, or one picture.
  final String folderUrl;
  final String muscleGroup;

  @override
  Widget build(BuildContext context) {
    if (isPictureLink(folderUrl)) {
      return _buildPicture(context, folderUrl, 'Demonstration');
    }

    return Row(
      children: [
        Expanded(child: _buildPicture(context, '$folderUrl/0.jpg', 'Start')),
        const SizedBox(width: 8),
        Expanded(child: _buildPicture(context, '$folderUrl/1.jpg', 'Finish')),
      ],
    );
  }

  Widget _buildPicture(BuildContext context, String url, String label) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            color: muscleColor(muscleGroup),
            child: AspectRatio(
              aspectRatio: 1.2,
              child: Image.network(
                url,
                fit: BoxFit.cover,
                cacheWidth: 500, // uses less memory than the full photo
                semanticLabel: label == 'Demonstration'
                    ? label
                    : '$label position',
                // Without internet, the icon of the muscle group is shown
                errorBuilder: (context, error, stackTrace) => Icon(
                  muscleIcon(muscleGroup),
                  size: 48,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
