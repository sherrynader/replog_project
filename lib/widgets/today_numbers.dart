import 'package:flutter/material.dart';

import 'number_card.dart';

/// Today's water and active minutes, side by side.
class TodayNumbers extends StatelessWidget {
  const TodayNumbers({super.key, required this.waterMl, required this.minutes});

  final int waterMl;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;

    return Row(
      children: [
        Expanded(
          child: NumberCard(
            label: 'Water',
            number: '$waterMl',
            unit: 'ml',
            color: color,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: NumberCard(
            label: 'Active',
            number: '$minutes',
            unit: 'min',
            color: color,
          ),
        ),
      ],
    );
  }
}
