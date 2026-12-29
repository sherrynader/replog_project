import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/exercise.dart';
import '../../widgets/app_card.dart';
import '../../widgets/exercise_pictures.dart';
import '../../widgets/video_box.dart';

/// The photos of an exercise and a button that plays its video.
/// The video opens in the place of the photos.
class ExerciseMedia extends StatefulWidget {
  const ExerciseMedia({super.key, required this.exercise});

  final Exercise exercise;

  @override
  State<ExerciseMedia> createState() => _ExerciseMediaState();
}

class _ExerciseMediaState extends State<ExerciseMedia> {
  // The video is only downloaded after the user taps the button.
  bool _showsVideo = false;
  bool _hasFailed = false;

  void _playVideo() {
    setState(() {
      _showsVideo = true;
      _hasFailed = false;
    });
  }

  /// Goes back to the photos when the video cannot load.
  void _onVideoFailed() {
    setState(() {
      _showsVideo = false;
      _hasFailed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final imageUrl = widget.exercise.imageUrl;
    final videoUrl = widget.exercise.videoUrl;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (_showsVideo && videoUrl != null) ...[
            VideoBox(url: videoUrl, onFailed: _onVideoFailed),
            // The licence of these videos asks for this line.
            if (videoUrl.contains('wger.de'))
              Text(
                'Video: Goulart, wger.de, CC BY-SA 4.0',
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ] else ...[
            if (imageUrl != null)
              ExercisePictures(
                folderUrl: imageUrl,
                muscleGroup: widget.exercise.muscleGroup,
              ),
            if (_hasFailed)
              Text(
                'The video could not load. Check your internet.',
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            if (videoUrl != null) _buildPlayButton(textTheme),
          ],
        ],
      ),
    );
  }

  Widget _buildPlayButton(TextTheme textTheme) {
    return FilledButton.icon(
      onPressed: _playVideo,
      icon: const Icon(Icons.play_arrow_rounded),
      label: Text(_hasFailed ? 'Try again' : 'Play video'),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.blueTint,
        foregroundColor: AppColors.ink,
        textStyle: textTheme.bodyLarge,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
