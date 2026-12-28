import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../core/app_colors.dart';

/// Plays one video from the internet. Tapping it pauses or plays.
class VideoBox extends StatefulWidget {
  const VideoBox({super.key, required this.url, required this.onFailed});

  /// Tests replace this with a fake player.
  @visibleForTesting
  static VideoPlayerController Function(Uri url) createPlayer = (url) {
    return VideoPlayerController.networkUrl(
      url,
      // Do not stop the music the user is listening to
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
  };

  final String url;

  /// Called when the video cannot be loaded or stops with an error.
  final VoidCallback onFailed;

  @override
  State<VideoBox> createState() => _VideoBoxState();
}

class _VideoBoxState extends State<VideoBox> {
  late final VideoPlayerController _player;

  @override
  void initState() {
    super.initState();
    _player = VideoBox.createPlayer(Uri.parse(widget.url));
    _load();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      await _player.initialize().timeout(const Duration(seconds: 20));
      await _player.setLooping(true);
      await _player.setVolume(0);
      if (!mounted) return; // closed while it was loading
      _player.addListener(_checkForError);
      await _player.play();
    } catch (error) {
      debugPrint('Loading the video failed: $error');
      if (mounted) widget.onFailed();
    }
  }

  /// The internet can also stop in the middle of the video.
  void _checkForError() {
    if (!_player.value.hasError) return;
    _player.removeListener(_checkForError);
    widget.onFailed();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 190,
        color: AppColors.ink,
        alignment: Alignment.center,
        // Rebuilds when the player loads, plays or pauses
        child: ValueListenableBuilder(
          valueListenable: _player,
          builder: (context, video, child) {
            if (!video.isInitialized) {
              return const CircularProgressIndicator(
                color: AppColors.orange,
                semanticsLabel: 'Loading the video',
              );
            }
            return _buildPlayer(video);
          },
        ),
      ),
    );
  }

  Widget _buildPlayer(VideoPlayerValue video) {
    return Semantics(
      button: true,
      label: video.isPlaying ? 'Pause video' : 'Play video',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque, // the whole box can be tapped
        onTap: video.isPlaying ? _player.pause : _player.play,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: video.aspectRatio,
                child: VideoPlayer(_player),
              ),
            ),
            if (!video.isPlaying)
              const CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.orange,
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 36,
                  color: AppColors.ink,
                ),
              )
            else if (video.isBuffering)
              const CircularProgressIndicator(color: AppColors.orange),
          ],
        ),
      ),
    );
  }
}
