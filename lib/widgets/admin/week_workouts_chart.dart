import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_dates.dart';
import '../../models/admin_stats.dart';

/// One bar for each day of this week, Saturday first. Today is orange.
class WeekWorkoutsChart extends StatelessWidget {
  const WeekWorkoutsChart({super.key, required this.days, required this.today});

  final List<DayCount> days;
  final DateTime today;

  static const _names = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  @override
  Widget build(BuildContext context) {
    final most = max(1, days.map((day) => day.count).reduce(max));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (index, day) in days.indexed)
          Expanded(child: _buildDay(context, _names[index], day, most)),
      ],
    );
  }

  Widget _buildDay(BuildContext context, String name, DayCount day, int most) {
    final style = Theme.of(context).textTheme.bodyMedium;

    return Semantics(
      label: '$name, ${day.count} workouts',
      excludeSemantics: true,
      child: Column(
        spacing: 4,
        children: [
          _fit(Text('${day.count}', style: style)),
          Container(
            // A day without workouts keeps a thin line
            height: 2 + 108 * day.count / most,
            width: 24,
            decoration: BoxDecoration(
              color: isToday(day.day, now: today)
                  ? AppColors.orange
                  : Theme.of(context).colorScheme.primary,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ),
          _fit(
            Text(
              name,
              style: style?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Shrinks large text that is wider than its day.
  Widget _fit(Widget child) => FittedBox(fit: BoxFit.scaleDown, child: child);
}
