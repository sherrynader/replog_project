import 'dart:math';

import 'package:flutter/material.dart';

import '../core/suggestion_rules.dart';
import 'muscle_radar.dart';

/// Which muscles got the most sets in the last 30 days.
class MuscleBalanceCard extends StatelessWidget {
  const MuscleBalanceCard({super.key, required this.sets});

  /// Sets by muscle group over 30 days, as recentSets() returns them.
  final Map<String, int> sets;

  /// The chart in words, for screen readers.
  String get _spoken {
    final parts = [
      for (final muscle in muscleGroups) '$muscle ${sets[muscle] ?? 0}',
    ];
    return 'Muscle balance, sets in 30 days: ${parts.join(', ')}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final busiest = sets.values.fold(0, max);
    // At least the weekly target, so a few sets do not look like a lot
    final most = max(busiest, weeklySetTarget);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Muscle balance', style: textTheme.titleLarge),
            if (busiest == 0)
              const Text('Record a workout to see your balance.')
            else ...[
              Text('Sets in 30 days. Outer ring: $most'),
              LayoutBuilder(
                builder: (context, box) => Center(
                  child: Semantics(
                    label: _spoken,
                    excludeSemantics: true,
                    child: MuscleRadar(
                      sets: sets,
                      most: most,
                      side: min(box.maxWidth, 280),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
