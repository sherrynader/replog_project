import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_dates.dart';
import '../core/progress_stats.dart';
import '../screens/home/home_colors.dart';

/// Active minutes per week, as one bar for each week.
class MinutesCard extends StatelessWidget {
  const MinutesCard({super.key, required this.weeks});

  final List<WeekStats> weeks;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final most = weeks.map((week) => week.minutes).fold(1, max);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Minutes per week', style: textTheme.titleLarge),
            for (final (index, week) in weeks.indexed) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text(formatDate(week.weekStart))),
                  Text('${week.minutes} min'),
                ],
              ),
              const SizedBox(height: 4),
              // The longest week fills the whole bar
              LinearProgressIndicator(
                value: week.minutes / most,
                color: index == weeks.length - 1
                    ? HomeColors.orange
                    : HomeColors.blue,
                backgroundColor: HomeColors.background,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
