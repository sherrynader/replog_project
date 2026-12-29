import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/exercise.dart';
import '../../models/profile.dart';
import '../../screens/exercises/exercise_photo.dart';
import '../app_card.dart';
import 'admin_tag.dart';

/// One shared exercise with its photo, details, and the Edit and Archive
/// buttons. An archived exercise has Restore instead.
class AdminExerciseCard extends StatelessWidget {
  const AdminExerciseCard({
    super.key,
    required this.exercise,
    required this.onEdit,
    required this.onArchive,
  });

  final Exercise exercise;
  final VoidCallback onEdit;

  /// Null while the exercise is being saved.
  final VoidCallback? onArchive;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final level = fitnessLevels[exercise.difficulty];
    final hasVideo = exercise.videoUrl != null;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            spacing: 16,
            children: [
              SizedBox.square(
                dimension: 80,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: ExercisePhoto(exercise: exercise),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text(exercise.name, style: textTheme.titleLarge),
                    Text(
                      exercise.equipment.isEmpty
                          ? 'No equipment'
                          : exercise.equipment,
                      style: textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        AdminTag(
                          label: muscleGroupLabel(exercise.muscleGroup),
                          color: AppColors.blueTint,
                        ),
                        if (level != null)
                          AdminTag(label: level, color: AppColors.tealTint),
                        if (hasVideo)
                          const AdminTag(
                            label: 'Video',
                            color: AppColors.orangeTint,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildButton(context, Icons.edit_rounded, 'Edit', onEdit),
              exercise.isArchived
                  ? _buildButton(
                      context,
                      Icons.unarchive_rounded,
                      'Restore',
                      onArchive,
                    )
                  : _buildButton(
                      context,
                      Icons.archive_rounded,
                      'Archive',
                      onArchive,
                      color: Theme.of(context).colorScheme.error,
                    ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback? onPressed, {
    Color? color,
  }) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      // Screen readers say which exercise the button belongs to
      label: Text(label, semanticsLabel: '$label ${exercise.name}'),
      style: TextButton.styleFrom(
        foregroundColor: color ?? Theme.of(context).colorScheme.primary,
        textStyle: Theme.of(context).textTheme.bodyMedium,
        minimumSize: const Size(48, 48),
      ),
    );
  }
}
