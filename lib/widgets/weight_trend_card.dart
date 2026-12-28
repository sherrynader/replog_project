import 'package:flutter/material.dart';

import '../core/progress_stats.dart';
import '../models/weight_log.dart';
import 'weight_chart.dart';

/// Where the weight is heading, using the 7-day average.
class WeightTrendCard extends StatelessWidget {
  const WeightTrendCard({super.key, required this.weights});

  /// Newest first.
  final List<WeightLog> weights;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final latest = weights.firstOrNull;
    // The 7 days end at the latest entry, so an old history still shows
    final average = latest == null
        ? null
        : sevenDayAverage(weights, latest.logDate);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Weight trend', style: textTheme.titleLarge),
            Text(
              average == null
                  ? 'Add a weight to see your trend.'
                  : '7-day average: ${formatKg(average)} kg',
            ),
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
      ),
    );
  }
}
