import 'package:flutter/material.dart';

import '../core/suggestion_rules.dart';
import 'muscle_tile.dart';

/// The sets each muscle got in the last 7 days, as six tiles two across.
class MuscleSetsCard extends StatelessWidget {
  const MuscleSetsCard({
    super.key,
    required this.sets,
    required this.suggested,
    required this.selected,
    required this.onSelect,
  });

  /// Sets by muscle group, as recentSets() returns them.
  final Map<String, int> sets;
  final String suggested;
  final String selected;
  final ValueChanged<String> onSelect;

  Widget _buildTile(String muscle) {
    return Expanded(
      child: MuscleTile(
        muscle: muscle,
        sets: sets[muscle] ?? 0,
        isSelected: muscle == selected,
        isSuggested: muscle == suggested,
        onTap: () => onSelect(muscle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      // Keeps each tile a separate item for screen readers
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
            const Text('Target: $weeklySetTarget sets each. Tap to switch.'),
            for (var i = 0; i < muscleGroups.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                // Both tiles of a pair are as tall as the taller one
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTile(muscleGroups[i]),
                      const SizedBox(width: 8),
                      _buildTile(muscleGroups[i + 1]),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
