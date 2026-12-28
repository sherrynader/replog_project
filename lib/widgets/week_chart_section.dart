import 'package:flutter/material.dart';

import '../core/app_dates.dart';
import '../core/progress_stats.dart';
import '../screens/home/home_colors.dart';
import 'week_bar_chart.dart';

/// The workouts chart with its title and the numbers of the tapped week.
class WeekChartSection extends StatefulWidget {
  const WeekChartSection({super.key, required this.weeks, this.goal});

  final List<WeekStats> weeks;
  final int? goal;

  @override
  State<WeekChartSection> createState() => _WeekChartSectionState();
}

class _WeekChartSectionState extends State<WeekChartSection> {
  /// The tapped bar, or null to show the current week.
  int? _tapped;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: HomeColors.surface,
    );
    final selected = _tapped ?? widget.weeks.length - 1;
    final week = widget.weeks[selected];
    final word = week.workoutCount == 1 ? 'workout' : 'workouts';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.goal == null
              ? 'Workouts per week'
              : 'Workouts per week. Line: goal of ${widget.goal}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
        const SizedBox(height: 8),
        WeekBarChart(
          weeks: widget.weeks,
          goal: widget.goal,
          selected: selected,
          onSelect: (index) => setState(() => _tapped = index),
        ),
        const SizedBox(height: 8),
        Text(
          'Week of ${formatDate(week.weekStart)}: '
          '${week.workoutCount} $word, ${week.minutes} min',
          style: style?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
