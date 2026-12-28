import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_dates.dart';
import '../core/progress_stats.dart';
import '../screens/home/home_colors.dart';

/// Workouts per week as bars, with a line at the weekly goal. The last bar is
/// this week, in orange. A bar is 20 high per workout, less if that won't fit.
/// Tapping a bar selects its week.
class WeekBarChart extends StatelessWidget {
  const WeekBarChart({
    super.key,
    required this.weeks,
    required this.selected,
    required this.onSelect,
    this.goal,
  });

  final List<WeekStats> weeks;
  final int? goal;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final white = textTheme.bodyMedium?.copyWith(color: HomeColors.surface);
    // The goal counts too, so its line is always inside the chart
    final most = weeks.map((week) => week.workoutCount).fold(goal ?? 0, max);
    final step = most > 5 ? 100 / most : 20.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Bars stand on the bottom edge, so the line can be placed from it
        SizedBox(
          height: 136,
          child: Stack(
            children: [
              Row(
                // The whole column can be tapped, not only the bar
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, week) in weeks.indexed)
                    Expanded(child: _buildBar(index, week, step, white)),
                ],
              ),
              if (goal != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 4 + goal! * step,
                  // Taps go through the line to the bar
                  child: IgnorePointer(
                    child: Container(height: 2, color: HomeColors.blueTint),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final week in weeks)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${week.weekStart.day}/${week.weekStart.month}',
                    style: white,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildBar(int index, WeekStats week, double step, TextStyle? style) {
    final isSelected = index == selected;
    final color = index == weeks.length - 1
        ? HomeColors.orange
        : HomeColors.blueLane;

    return Semantics(
      button: true,
      selected: isSelected,
      onTap: () => onSelect(index),
      label:
          'Week of ${formatDate(week.weekStart)}, '
          '${week.workoutCount} workouts, ${week.minutes} minutes',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onSelect(index),
        borderRadius: BorderRadius.circular(8),
        child: _buildColumn(week, step, style, color, isSelected),
      ),
    );
  }

  Widget _buildColumn(
    WeekStats week,
    double step,
    TextStyle? style,
    Color color,
    bool isSelected,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('${week.workoutCount}', style: style),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 4 + week.workoutCount * step,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            // A white edge marks the tapped week
            border: isSelected
                ? Border.all(color: HomeColors.surface, width: 2)
                : null,
          ),
        ),
      ],
    );
  }
}
