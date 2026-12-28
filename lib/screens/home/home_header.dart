import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Temporary copy of the plan's top block, until Member 1 adds top_header.dart.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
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
    // White status bar icons, because the block is dark
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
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
          children: [
            // Four circles with the same centre, each one larger
            for (final size in [88.0, 148.0, 208.0, 268.0])
              Positioned(
                top: 40 - size / 2,
                right: 40 - size / 2,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: laneColor, width: 14),
                  ),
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
