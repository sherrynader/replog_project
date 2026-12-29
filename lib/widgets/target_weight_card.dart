import 'package:flutter/material.dart';

import '../core/progress_stats.dart';
import '../models/weight_log.dart';
import 'app_card.dart';
import 'card_link.dart';

/// How far the 7-day average weight is from the target.
class TargetWeightCard extends StatelessWidget {
  const TargetWeightCard({
    super.key,
    required this.weights,
    required this.target,
    required this.onSetTarget,
  });

  /// Newest first.
  final List<WeightLog> weights;
  final double? target;
  final VoidCallback onSetTarget;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Target weight', style: textTheme.titleLarge),
          ..._buildBody(context),
        ],
      ),
    );
  }

  List<Widget> _buildBody(BuildContext context) {
    final goal = target;
    if (goal == null) {
      return [CardLink(label: 'Set a target weight', onTap: onSetTarget)];
    }
    if (weights.isEmpty) {
      return [Text('Add a weight to track your way to ${formatKg(goal)} kg.')];
    }

    // The oldest entry is where the user started
    final start = weights.last.weightKg;
    // An average, so one light morning does not count as reaching the target
    final now = sevenDayAverage(weights, weights.first.logDate)!;

    return [
      Text(targetMessage(start, now, goal)),
      const SizedBox(height: 8),
      LinearProgressIndicator(
        value: targetShare(start, now, goal),
        color: Theme.of(context).colorScheme.tertiary,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        minHeight: 10,
        borderRadius: BorderRadius.circular(5),
      ),
      const SizedBox(height: 4),
      Text('Started at ${formatKg(start)} kg'),
    ];
  }
}
