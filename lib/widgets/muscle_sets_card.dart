import 'dart:math';

import 'package:flutter/material.dart';

import '../core/suggestion_rules.dart';
import 'muscle_sets_row.dart';

/// The sets each muscle got in the last 7 days. The suggested one is orange.
class MuscleSetsCard extends StatelessWidget {
  const MuscleSetsCard({super.key, required this.sets, required this.chosen});

  /// Sets by muscle group, as recentSets() returns them.
  final Map<String, int> sets;
  final String chosen;

  @override
  Widget build(BuildContext context) {
    // The busiest muscle fills its whole bar
    final most = sets.values.fold(1, max);

    return Card(
      // Keeps each row a separate item for screen readers
      semanticContainer: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Sets in the last 7 days',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            for (final muscle in muscleGroups)
              MuscleSetsRow(
                muscle: muscle,
                sets: sets[muscle] ?? 0,
                share: (sets[muscle] ?? 0) / most,
                isChosen: muscle == chosen,
              ),
          ],
        ),
      ),
    );
  }
}
