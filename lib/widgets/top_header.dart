// Starter version from Member 2. Member 1 owns this file and can edit it.
import 'package:flutter/material.dart';

/// The coloured block at the top of a screen, with circle outlines that look
/// like the lanes of a running track.
class TopHeader extends StatelessWidget {
  const TopHeader({
    super.key,
    required this.color,
    required this.laneColor,
    required this.height,
    required this.child,
  });

  final Color color;
  final Color laneColor;
  final double height;
  final Widget child;

  // All circles share one centre, this far from the top and right edges.
  static const double _centre = 40;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      // Cuts off the parts of the circles outside the rounded block.
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Stack(
        children: [
          // Back layer: the four circle outlines.
          for (final size in const [88.0, 148.0, 208.0, 268.0])
            Positioned(
              // Moving back by half the size puts the middle on the centre.
              top: _centre - size / 2,
              right: _centre - size / 2,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: laneColor, width: 14),
                ),
              ),
            ),
          // Front layer: the title and buttons, filling the whole block.
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 52, 24, 24),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
