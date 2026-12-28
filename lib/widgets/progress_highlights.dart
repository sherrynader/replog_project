import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_dates.dart';
import '../core/progress_stats.dart';
import '../models/weight_log.dart';
import 'number_card.dart';

/// The 7-day average weight and the heaviest lift, side by side. The average
/// is shown so that one heavy morning does not look like a setback.
class ProgressHighlights extends StatelessWidget {
  const ProgressHighlights({
    super.key,
    required this.weights,
    required this.lifts,
  });

  /// Newest first.
  final List<WeightLog> weights;

  /// Heaviest first.
  final List<BestLift> lifts;

  /// Such as "Down 1.5 kg since 1 Dec 2026".
  String _change(double? average) {
    if (average == null || weights.length < 2) return 'No change to show yet';
    final difference = average - weights.last.weightKg;
    final since = formatDate(weights.last.logDate);
    if (difference.abs() < 0.05) return 'No change since $since';
    final word = difference < 0 ? 'Down' : 'Up';
    final kg = double.parse(difference.abs().toStringAsFixed(1));
    return '$word ${formatKg(kg)} kg since $since';
  }

  @override
  Widget build(BuildContext context) {
    final latest = weights.firstOrNull;
    // Of the week ending with the latest entry, so there always is one
    final average = latest == null
        ? null
        : sevenDayAverage(weights, latest.logDate);
    final best = lifts.firstOrNull;

    // IntrinsicHeight makes both cards as tall as the taller one
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: NumberCard(
              label: 'Weight',
              icon: Icons.monitor_weight_rounded,
              number: average == null ? '0' : formatKg(average),
              unit: 'kg',
              color: AppColors.tealTint,
              child: Text('7-day average. ${_change(average)}'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: NumberCard(
              label: 'Best lift',
              icon: Icons.emoji_events_rounded,
              number: best == null ? '0' : formatKg(best.weightKg),
              unit: 'kg',
              color: AppColors.orangeTint,
              child: Text(best?.exerciseName ?? 'No lifts yet'),
            ),
          ),
        ],
      ),
    );
  }
}
