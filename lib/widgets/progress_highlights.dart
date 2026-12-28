import 'package:flutter/material.dart';

import '../core/app_dates.dart';
import '../core/progress_stats.dart';
import '../models/weight_log.dart';
import '../screens/home/home_colors.dart';
import 'number_card.dart';

/// The latest weight and the heaviest lift, side by side.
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
  String get _change {
    if (weights.length < 2) return 'No change to show yet';
    final difference = weights.first.weightKg - weights.last.weightKg;
    final since = formatDate(weights.last.logDate);
    if (difference == 0) return 'No change since $since';
    final word = difference < 0 ? 'Down' : 'Up';
    final kg = double.parse(difference.abs().toStringAsFixed(1));
    return '$word ${formatKg(kg)} kg since $since';
  }

  @override
  Widget build(BuildContext context) {
    final latest = weights.firstOrNull;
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
              number: latest == null ? '0' : formatKg(latest.weightKg),
              unit: 'kg',
              color: HomeColors.tealTint,
              child: Text(_change),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: NumberCard(
              label: 'Best lift',
              icon: Icons.emoji_events_rounded,
              number: best == null ? '0' : formatKg(best.weightKg),
              unit: 'kg',
              color: HomeColors.orangeTint,
              child: Text(best?.exerciseName ?? 'No lifts yet'),
            ),
          ),
        ],
      ),
    );
  }
}
