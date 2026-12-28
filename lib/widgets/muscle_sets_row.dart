import 'package:flutter/material.dart';

import '../core/suggestion_rules.dart';
import '../screens/home/home_colors.dart';

/// One muscle group: its name, a bar towards the target and its sets.
/// A tick replaces the target once it is reached.
class MuscleSetsRow extends StatelessWidget {
  const MuscleSetsRow({
    super.key,
    required this.muscle,
    required this.sets,
    required this.isChosen,
  });

  final String muscle;
  final int sets;
  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final name = muscle[0].toUpperCase() + muscle.substring(1);
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontWeight: isChosen ? FontWeight.bold : null,
    );
    final isReached = sets >= weeklySetTarget;

    return Semantics(
      // Read as one sentence, not as three separate things
      label:
          '$name, $sets of $weeklySetTarget sets'
          '${isReached ? ', target reached' : ''}'
          '${isChosen ? ', suggested' : ''}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(width: 88 * textScale, child: Text(name, style: style)),
            Expanded(
              child: LinearProgressIndicator(
                // Never more than full
                value: (sets / weeklySetTarget).clamp(0.0, 1.0),
                color: isChosen ? HomeColors.orange : HomeColors.blue,
                // An orange track shows the choice even with no sets
                backgroundColor: isChosen
                    ? HomeColors.orangeTint
                    : HomeColors.background,
                minHeight: 10,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            SizedBox(
              width: 60 * textScale,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isReached)
                    const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: HomeColors.teal,
                    ),
                  Text(
                    isReached ? '$sets' : '$sets/$weeklySetTarget',
                    style: style,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
