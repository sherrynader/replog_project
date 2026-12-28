import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'track_circles.dart';

/// The coloured block at the top of every tab, with the track circles.
/// Only the colour, the height and the content change.
class TopHeader extends StatelessWidget {
  const TopHeader({
    super.key,
    required this.color,
    required this.laneColor,
    this.height,
    required this.child,
  });

  final Color color;
  final Color laneColor;

  /// Leave out to make the block as tall as its content.
  final double? height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Dark status bar icons on orange and the light tints, white on the rest
      value: color.computeLuminance() > 0.3
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        height: height,
        clipBehavior: Clip.antiAlias, // cuts the circles at the edge
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(36),
          ),
        ),
        child: Stack(
          // With a fixed height, the content fills the whole block
          fit: height == null ? StackFit.loose : StackFit.expand,
          children: [
            // Four circles with their centre 40 from the top right corner
            Positioned(
              top: 40 - 268 / 2,
              right: 40 - 268 / 2,
              child: TrackCircles(
                color: laneColor,
                sizes: const [88, 148, 208, 268],
              ),
            ),
            // The text goes last, so it sits on top
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 52, 24, 24),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
