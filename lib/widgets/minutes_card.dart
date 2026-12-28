import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_dates.dart';
import '../core/progress_stats.dart';
import '../screens/home/home_colors.dart';

/// Active minutes per week, one line for each week.
class MinutesCard extends StatelessWidget {
  const MinutesCard({super.key, required this.weeks});

  final List<WeekStats> weeks;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final most = weeks.map((week) => week.minutes).fold(1, max);

    return Card(
      // Keeps each week a separate item for screen readers
      semanticContainer: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Minutes per week', style: textTheme.titleLarge),
            const SizedBox(height: 4),
            for (final (index, week) in weeks.indexed)
              _buildWeek(textScale, week, most, index == weeks.length - 1),
          ],
        ),
      ),
    );
  }

  /// Date, bar and minutes. The longest week fills the whole bar.
  Widget _buildWeek(double textScale, WeekStats week, int most, bool isThis) {
    Widget fixed(double width, String text, TextAlign align) {
      return SizedBox(
        width: width * textScale,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: align == TextAlign.end
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: Text(text),
        ),
      );
    }

    return Semantics(
      label: 'Week of ${formatDate(week.weekStart)}, ${week.minutes} minutes',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            fixed(
              48,
              '${week.weekStart.day}/${week.weekStart.month}',
              TextAlign.start,
            ),
            Expanded(
              child: LinearProgressIndicator(
                value: week.minutes / most,
                color: isThis ? HomeColors.orange : HomeColors.blue,
                backgroundColor: HomeColors.background,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            fixed(68, '${week.minutes} min', TextAlign.end),
          ],
        ),
      ),
    );
  }
}
