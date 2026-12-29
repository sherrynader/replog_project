import 'package:flutter/material.dart';

/// Running-track circles with one shared centre: a border and no fill.
/// The parent places them, and the coloured box behind them cuts them off.
class TrackCircles extends StatelessWidget {
  const TrackCircles({
    super.key,
    required this.color,
    required this.sizes,
    this.lineWidth = 14,
  });

  final Color color;

  /// How wide each circle is, smallest first.
  final List<double> sizes;
  final double lineWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: sizes.last,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final size in sizes)
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: lineWidth),
              ),
            ),
        ],
      ),
    );
  }
}
