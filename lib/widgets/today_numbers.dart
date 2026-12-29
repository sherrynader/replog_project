import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import 'card_link.dart';
import 'number_card.dart';

/// Today's water and active minutes. Water's bar is today's; the active bar is
/// the week's, and says so. A link shows while today's number is 0. A bar
/// needs a goal to fill towards, so there is none without one.
class TodayNumbers extends StatelessWidget {
  const TodayNumbers({
    super.key,
    required this.waterMl,
    required this.waterTarget,
    required this.minutes,
    required this.weekMinutes,
    required this.weekTarget,
    required this.onAddWater,
    required this.onLogActivity,
  });

  final int waterMl;
  final int minutes;

  /// The daily water goal in ml, or null without one.
  final int? waterTarget;

  final int weekMinutes;

  /// The weekly active minutes goal, or null without one.
  final int? weekTarget;

  final VoidCallback onAddWater;
  final VoidCallback onLogActivity;

  Widget _bar(double share, Color color) {
    return LinearProgressIndicator(
      value: share.clamp(0.0, 1.0),
      color: color,
      backgroundColor: AppColors.surface,
      minHeight: 6,
      borderRadius: BorderRadius.circular(3),
    );
  }

  /// Today's water against the goal, as a bar and in words.
  Widget? _water(BuildContext context) {
    final target = waterTarget;
    if (target == null) return null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _bar(waterMl / target, AppColors.teal),
        const SizedBox(height: 4),
        Text(
          'of $target ml today',
          // The card stays light in dark mode, so its text stays ink
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.ink),
        ),
      ],
    );
  }

  /// The week's minutes against the weekly target, as a bar and in words.
  Widget _week(BuildContext context) {
    final target = weekTarget;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (target != null) ...[
          _bar(weekMinutes / target, AppColors.orange),
          const SizedBox(height: 4),
        ],
        Text(
          target == null
              ? '$weekMinutes min this week'
              : '$weekMinutes of $target min this week',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.ink),
        ),
      ],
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
              color: AppColors.tealTint,
              child: waterMl == 0
                  ? CardLink(
                      label: 'Add water',
                      color: AppColors.ink,
                      onTap: onAddWater,
                    )
                  : _water(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: NumberCard(
              label: 'Active',
              icon: Icons.bolt_rounded,
              number: '$minutes',
              unit: 'min',
              color: AppColors.orangeTint,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (minutes == 0)
                    CardLink(
                      label: 'Log a walk',
                      color: AppColors.ink,
                      onTap: onLogActivity,
                    ),
                  if (weekMinutes > 0) _week(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
