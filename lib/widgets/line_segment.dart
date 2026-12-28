import 'dart:math';

import 'package:flutter/material.dart';

/// A straight line between two points of a Stack: a thin box, turned.
class LineSegment extends StatelessWidget {
  const LineSegment({
    super.key,
    required this.from,
    required this.to,
    required this.color,
    this.thickness = 1,
  });

  final Offset from;
  final Offset to;
  final Color color;
  final double thickness;

  @override
  Widget build(BuildContext context) {
    final step = to - from;
    final length = step.distance;
    final middle = (from + to) / 2;

    // Placed flat around the middle point, then turned to face the ends
    return Positioned(
      left: middle.dx - length / 2,
      top: middle.dy - thickness / 2,
      width: length,
      height: thickness,
      child: Transform.rotate(
        angle: atan2(step.dy, step.dx),
        child: ColoredBox(color: color),
      ),
    );
  }
}
