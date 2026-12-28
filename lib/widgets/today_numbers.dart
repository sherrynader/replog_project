import 'package:flutter/material.dart';

import '../screens/home/home_colors.dart';
import 'card_link.dart';
import 'number_card.dart';

/// Today's water and active minutes. Each has a bar, or a link while it is 0.
class TodayNumbers extends StatelessWidget {
  const TodayNumbers({
    super.key,
    required this.waterMl,
    required this.waterShare,
    required this.minutes,
    required this.minutesShare,
    required this.onAddWater,
    required this.onLogActivity,
  });

  final int waterMl;
  final int minutes;

  /// How full each bar is, from 0 to 1.
  final double waterShare;
  final double minutesShare;

  final VoidCallback onAddWater;
  final VoidCallback onLogActivity;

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
    // Both cards are as tall as the taller one
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: NumberCard(
              label: 'Water',
              icon: Icons.water_drop_rounded,
              number: '$waterMl',
              unit: 'ml',
              color: HomeColors.tealTint,
              child: waterMl == 0
                  ? CardLink(
                      label: 'Add water',
                      color: HomeColors.ink,
                      onTap: onAddWater,
                    )
                  : _bar(waterShare, HomeColors.teal),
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
              child: minutes == 0
                  ? CardLink(
                      label: 'Log a walk',
                      color: HomeColors.ink,
                      onTap: onLogActivity,
                    )
                  : _bar(minutesShare, HomeColors.orange),
            ),
          ),
        ],
      ),
    );
  }
}
