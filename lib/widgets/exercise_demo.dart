import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_colors.dart';
import '../models/exercise.dart';
import '../notifiers/exercises_notifier.dart';
import 'exercise_pictures.dart';
import 'video_box.dart';

/// Finds an exercise in the library, or null when it was deleted from it.
Exercise? findExercise(List<Exercise> library, String? id) {
  for (final exercise in library) {
    if (exercise.id == id) return exercise;
  }
  return null;
}

/// The part of an exercise card that shows how to do the exercise: photos,
/// a video when there is one, and otherwise the written steps.
/// It uses the exercise library, so old workouts get it too.
class ExerciseDemo extends ConsumerStatefulWidget {
  const ExerciseDemo({
    super.key,
    required this.exerciseId,
    required this.startsOpen,
  });

  final String? exerciseId;
  final bool startsOpen;

  @override
  ConsumerState<ExerciseDemo> createState() => _ExerciseDemoState();
}

class _ExerciseDemoState extends ConsumerState<ExerciseDemo> {
  late bool _isOpen = widget.startsOpen;

  // The video is only downloaded after the user taps Play
  bool _showsVideo = false;
  bool _hasVideoFailed = false;

  void _toggle() {
    setState(() {
      _isOpen = !_isOpen;
      _showsVideo = false;
    });
  }

  void _playVideo() {
    setState(() {
      _showsVideo = true;
      _hasVideoFailed = false;
    });
  }

  void _onVideoFailed() {
    setState(() {
      _showsVideo = false;
      _hasVideoFailed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final exercise = findExercise(
      ref.watch(exercisesProvider).items,
      widget.exerciseId,
    );

    final hasDemo =
        exercise != null &&
        (exercise.imageUrl != null ||
            exercise.videoUrl != null ||
            exercise.instructions.isNotEmpty);
    if (!hasDemo) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(
          'No demonstration for this exercise',
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _toggle,
          icon: Icon(
            _isOpen
                ? Icons.keyboard_arrow_up_rounded
                : Icons.keyboard_arrow_down_rounded,
          ),
          label: Text(_isOpen ? 'Hide demonstration' : 'Show how to do it'),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.primary,
            textStyle: textTheme.bodyMedium,
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.only(right: 8),
          ),
        ),
        if (_isOpen) _buildDemo(textTheme, exercise),
      ],
    );
  }

  Widget _buildDemo(TextTheme textTheme, Exercise exercise) {
    final imageUrl = exercise.imageUrl;
    final videoUrl = exercise.videoUrl;

    if (_showsVideo && videoUrl != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VideoBox(url: videoUrl, onFailed: _onVideoFailed),
          // The licence of these videos asks for this line
          if (videoUrl.contains('wger.de'))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Video: Goulart, wger.de, CC BY-SA 4.0',
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (imageUrl != null)
          ExercisePictures(
            folderUrl: imageUrl,
            muscleGroup: exercise.muscleGroup,
          ),
        if (_hasVideoFailed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'The video could not load. Check your internet.',
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        if (videoUrl != null) ...[
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _playVideo,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(_hasVideoFailed ? 'Try again' : 'Play video'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.blueTint,
              foregroundColor: AppColors.ink,
              textStyle: textTheme.bodyMedium,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
        // The written steps help when there is no video to watch
        if (videoUrl == null || _hasVideoFailed) _buildSteps(exercise),
      ],
    );
  }

  /// Every sentence or line of the instructions becomes one numbered step.
  Widget _buildSteps(Exercise exercise) {
    final textTheme = Theme.of(context).textTheme;
    // A step ends at a new line too, because admins write one on each line
    final steps = exercise.instructions.split(RegExp(r'\. |\n'));

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < steps.length; i++)
            if (steps[i].trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${i + 1}. ${steps[i]}',
                  style: textTheme.bodyMedium,
                ),
              ),
        ],
      ),
    );
  }
}
