import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_dates.dart';
import '../core/progress_stats.dart';
import '../models/weight_log.dart';
import 'line_segment.dart';

/// A dot for each weigh-in and a line through the 7-day averages, for the
/// 90 days up to the latest entry. Needs at least two entries in that time.
class WeightChart extends StatelessWidget {
  const WeightChart({super.key, required this.weights});

  /// Newest first.
  final List<WeightLog> weights;

  static const double height = 140;

  /// The entries the chart draws, oldest first.
  static List<WeightLog> shownFrom(List<WeightLog> weights) {
    if (weights.isEmpty) return [];
    final latest = weights.first.logDate;
    final first = DateTime(latest.year, latest.month, latest.day - 89);
    return [
      for (final log in weights.reversed)
        if (!log.logDate.isBefore(first)) log,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final shown = shownFrom(weights);
    final averages = [
      for (final log in shown) sevenDayAverage(weights, log.logDate)!,
    ];
    // Half a kilo of room above and below the lightest and heaviest
    final kilos = [for (final log in shown) log.weightKg];
    final low = kilos.reduce(min) - 0.5;
    final high = kilos.reduce(max) + 0.5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${formatKg(kilos.reduce(max))} kg highest'),
        SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, box) =>
                _buildPlot(context, box.maxWidth, shown, averages, low, high),
          ),
        ),
        Text('${formatKg(kilos.reduce(min))} kg lowest'),
        const SizedBox(height: 4),
        // The first and last day under the two ends. With very large text
        // they go on two lines.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(formatDate(shown.first.logDate)),
            Text(formatDate(shown.last.logDate)),
          ],
        ),
      ],
    );
  }

  Widget _buildPlot(
    BuildContext context,
    double width,
    List<WeightLog> shown,
    List<double> averages,
    double low,
    double high,
  ) {
    final start = shown.first.logDate;
    final days = max(1, shown.last.logDate.difference(start).inDays);

    // Across by date and up by weight, 6 in from the sides for the dots
    Offset point(WeightLog log, double kg) {
      final across = log.logDate.difference(start).inDays / days;
      final up = (kg - low) / (high - low);
      return Offset(6 + across * (width - 12), height * (1 - up));
    }

    final line = [
      for (final (i, log) in shown.indexed) point(log, averages[i]),
    ];

    return Stack(
      children: [
        for (var i = 1; i < line.length; i++)
          LineSegment(
            from: line[i - 1],
            to: line[i],
            color: Theme.of(context).colorScheme.tertiary,
            thickness: 3,
          ),
        for (final log in shown)
          Positioned(
            key: ValueKey('weight-${log.id}'),
            left: point(log, log.weightKg).dx - 5,
            top: point(log, log.weightKg).dy - 5,
            child: CircleAvatar(
              radius: 5,
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          ),
      ],
    );
  }
}
