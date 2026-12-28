import 'package:flutter/material.dart';

import '../screens/home/home_colors.dart';
import 'number_card.dart';

/// Today's water and active minutes, each with a bar under it.
class TodayNumbers extends StatelessWidget {
  const TodayNumbers({
    super.key,
    required this.waterMl,
    required this.waterShare,
    required this.minutes,
    required this.minutesShare,
  });

  final int waterMl;
  final int minutes;

  /// How full each bar is, from 0 to 1.
  final double waterShare;
  final double minutesShare;

  Widget _bar(double share, Color color) {
    return LinearProgressIndicator(
      value: share.clamp(0.0, 1.0),
      color: color,
      backgroundColor: HomeColors.surface,
      minHeight: 6,
      borderRadius: BorderRadius.circular(3),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: NumberCard(
            label: 'Water',
            icon: Icons.water_drop_rounded,
            number: '$waterMl',
            unit: 'ml',
            color: HomeColors.tealTint,
            child: _bar(waterShare, HomeColors.teal),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: NumberCard(
            label: 'Active',
            icon: Icons.bolt_rounded,
            number: '$minutes',
            unit: 'min',
            color: HomeColors.orangeTint,
            child: _bar(minutesShare, HomeColors.orange),
          ),
        ),
      ],
    );
  }
}
