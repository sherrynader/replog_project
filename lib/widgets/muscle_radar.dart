import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/suggestion_rules.dart';
import 'line_segment.dart';

/// A radar chart of the sets for the six muscle groups. Each muscle has its own
/// direction, and more sets push its dot further out.
class MuscleRadar extends StatelessWidget {
  const MuscleRadar({
    super.key,
    required this.sets,
    required this.most,
    required this.side,
  });

  final Map<String, int> sets;

  /// The sets at the outer ring.
  final int most;

  /// Width and height of the chart.
  final double side;

  /// The point [distance] from the centre towards muscle number [index].
  /// The first points up and the rest follow clockwise, 60 degrees apart.
  Offset _point(int index, double distance) {
    final angle = -pi / 2 + index * pi / 3;
    return Offset(side / 2, side / 2) +
        Offset(cos(angle), sin(angle)) * distance;
  }

  /// The six sides of a shape with one corner for each muscle.
  List<Widget> _shape(List<Offset> corners, Color color, double thickness) {
    return [
      for (var i = 0; i < corners.length; i++)
        LineSegment(
          from: corners[i],
          to: corners[(i + 1) % corners.length],
          color: color,
          thickness: thickness,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Room is left around the rings for the names
    final radius = side / 2 - 56;
    final values = [
      for (final (i, muscle) in muscleGroups.indexed)
        _point(i, radius * (sets[muscle] ?? 0) / most),
    ];

    return SizedBox(
      width: side,
      height: side,
      child: Stack(
        children: [
          // Half and full rings, then the spokes
          for (final share in [0.5, 1.0])
            ..._shape(
              [for (var i = 0; i < 6; i++) _point(i, radius * share)],
              AppColors.blueTint,
              1,
            ),
          for (var i = 0; i < 6; i++)
            LineSegment(
              from: _point(i, 0),
              to: _point(i, radius),
              color: AppColors.blueTint,
            ),
          // The user's shape, with a dot on each corner
          ..._shape(values, Theme.of(context).colorScheme.primary, 3),
          for (final (i, muscle) in muscleGroups.indexed)
            Positioned(
              key: ValueKey('dot-$muscle'),
              left: values[i].dx - 5,
              top: values[i].dy - 5,
              child: const CircleAvatar(
                radius: 5,
                backgroundColor: AppColors.orange,
              ),
            ),
          for (final (i, muscle) in muscleGroups.indexed)
            _buildName(context, _point(i, radius + 28), muscle),
        ],
      ),
    );
  }

  /// The muscle and its sets, centred on [centre].
  Widget _buildName(BuildContext context, Offset centre, String muscle) {
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final height = 40 * textScale;
    final name = muscle[0].toUpperCase() + muscle.substring(1);

    return Positioned(
      left: centre.dx - 32,
      top: centre.dy - height / 2,
      width: 64,
      height: height,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$name\n${sets[muscle] ?? 0}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}
