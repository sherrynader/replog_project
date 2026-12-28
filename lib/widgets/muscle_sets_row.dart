import 'package:flutter/material.dart';

import '../screens/home/home_colors.dart';

/// One muscle group: its name, a bar and the number of sets.
class MuscleSetsRow extends StatelessWidget {
  const MuscleSetsRow({
    super.key,
    required this.muscle,
    required this.sets,
    required this.share,
    required this.isChosen,
  });

  final String muscle;
  final int sets;

  /// How full the bar is, from 0 to 1.
  final double share;
  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final name = muscle[0].toUpperCase() + muscle.substring(1);
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontWeight: isChosen ? FontWeight.bold : null,
    );
    final word = sets == 1 ? 'set' : 'sets';

    return Semantics(
      // Read as one sentence, not as three separate things
      label: '$name, $sets $word${isChosen ? ', suggested' : ''}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(width: 88 * textScale, child: Text(name, style: style)),
            Expanded(
              child: LinearProgressIndicator(
                value: share,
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
              width: 32 * textScale,
              child: Text('$sets', textAlign: TextAlign.end, style: style),
            ),
          ],
        ),
      ),
    );
  }
}
