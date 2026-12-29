import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_dates.dart';
import '../../models/admin_stats.dart';
import '../line_segment.dart';

/// A line with the total number of users on each day.
/// Tapping or dragging over it shows the number of that day.
class UserGrowthChart extends StatefulWidget {
  const UserGrowthChart({super.key, required this.points});

  /// Oldest first, one for each day, at least two.
  final List<DayCount> points;

  @override
  State<UserGrowthChart> createState() => _UserGrowthChartState();
}

class _UserGrowthChartState extends State<UserGrowthChart> {
  static const double _height = 140;

  // The day that was tapped, or null for the last one
  int? _tapped;

  void _select(double x, double width) {
    final last = widget.points.length - 1;
    final index = (x / width * last).round().clamp(0, last);
    setState(() => _tapped = index);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final points = widget.points;
    // A shorter period can have fewer days than the one that was tapped
    final selected = min(_tapped ?? points.length - 1, points.length - 1);
    final chosen = points[selected];
    final users = chosen.count == 1 ? 'user' : 'users';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          '${chosen.count} $users on ${formatDate(chosen.day)}',
          style: textTheme.labelLarge,
        ),
        SizedBox(
          height: _height,
          child: LayoutBuilder(
            builder: (context, box) => GestureDetector(
              behavior: HitTestBehavior.opaque, // the whole chart can be tapped
              onTapDown: (tap) => _select(tap.localPosition.dx, box.maxWidth),
              onHorizontalDragUpdate: (drag) =>
                  _select(drag.localPosition.dx, box.maxWidth),
              child: _buildPlot(box.maxWidth, selected),
            ),
          ),
        ),
        // The first and last day under the two ends
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(formatDate(points.first.day), style: muted),
            Text(formatDate(points.last.day), style: muted),
          ],
        ),
      ],
    );
  }

  Widget _buildPlot(double width, int selected) {
    final points = widget.points;
    // The bottom is 0, so the line does not make the growth look bigger
    final most = max(1, points.map((point) => point.count).reduce(max));

    // 6 in from every side, so the dot fits
    Offset place(int index) {
      final across = index / (points.length - 1);
      final up = points[index].count / most;
      return Offset(6 + across * (width - 12), 6 + (1 - up) * (_height - 12));
    }

    final dot = place(selected);
    return Stack(
      children: [
        // The line at 0
        const Positioned(
          left: 0,
          right: 0,
          bottom: 5,
          child: SizedBox(
            height: 1,
            child: ColoredBox(color: AppColors.blueTint),
          ),
        ),
        for (int i = 1; i < points.length; i++)
          LineSegment(
            from: place(i - 1),
            to: place(i),
            color: Theme.of(context).colorScheme.primary,
            thickness: 2,
          ),
        // The card's colour around the dot keeps it apart from the line
        Positioned(
          left: dot.dx - 7,
          top: dot.dy - 7,
          child: CircleAvatar(
            radius: 7,
            backgroundColor: Theme.of(context).colorScheme.surface,
            child: const CircleAvatar(
              radius: 5,
              backgroundColor: AppColors.orange,
            ),
          ),
        ),
      ],
    );
  }
}
