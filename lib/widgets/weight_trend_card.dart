import 'package:flutter/material.dart';

import '../core/app_dates.dart';
import '../core/progress_stats.dart';
import '../models/weight_log.dart';
import 'app_card.dart';
import 'weight_chart.dart';

/// Where the weight is heading, using the 7-day average.
class WeightTrendCard extends StatelessWidget {
  const WeightTrendCard({super.key, required this.weights});

  /// Newest first.
  final List<WeightLog> weights;

  /// Such as "Down 1.5 kg since 1 Dec 2026".
  String _change(double average) {
    final difference = average - weights.last.weightKg;
    final since = formatDate(weights.last.logDate);
    if (difference.abs() < 0.05) return 'No change since $since';
    final word = difference < 0 ? 'Down' : 'Up';
    final kg = double.parse(difference.abs().toStringAsFixed(1));
    return '$word ${formatKg(kg)} kg since $since';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final latest = weights.firstOrNull;
    // The 7 days end at the latest entry, so an old history still shows
    final average = latest == null
        ? null
        : sevenDayAverage(weights, latest.logDate);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Weight trend', style: textTheme.titleLarge),
          Text(
            average == null
                ? 'Add a weight to see your trend.'
                : '7-day average: ${formatKg(average)} kg',
          ),
          if (average != null && weights.length >= 2) Text(_change(average)),
          if (WeightChart.shownFrom(weights).length >= 2) ...[
            const Text('Dots: weigh-ins. Line: 7-day average'),
            const SizedBox(height: 8),
            Semantics(
              label:
                  'Weight chart from '
                  '${formatKg(WeightChart.shownFrom(weights).first.weightKg)}'
                  ' to ${formatKg(latest!.weightKg)} kg',
              excludeSemantics: true,
              child: WeightChart(weights: weights),
            ),
          ] else if (average != null)
            const Text('Add another weight to see a chart.'),
        ],
      ),
    );
  }
}
