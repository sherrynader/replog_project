import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_dates.dart';
import 'app_card.dart';

/// The seven days from Saturday, with the workout days in orange.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.workoutDates});

  final List<DateTime> workoutDates;

  @override
  Widget build(BuildContext context) {
    const letters = ['S', 'S', 'M', 'T', 'W', 'T', 'F'];
    final start = startOfWeek(DateTime.now());

    return AppCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < 7; i++)
            _buildDay(
              context,
              letters[i],
              DateTime(start.year, start.month, start.day + i),
            ),
        ],
      ),
    );
  }

  Widget _buildDay(BuildContext context, String letter, DateTime day) {
    final textTheme = Theme.of(context).textTheme;
    final isDone = workoutDates.any((date) => isToday(date, now: day));

    return Column(
      children: [
        Text(
          letter,
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        CircleAvatar(
          radius: 16,
          backgroundColor: isDone
              ? AppColors.orange
              : Theme.of(context).scaffoldBackgroundColor,
          child: Text(
            '${day.day}',
            style: textTheme.bodyMedium?.copyWith(
              // Orange keeps its colour in dark mode, so its text stays ink
              color: isDone ? AppColors.ink : null,
            ),
          ),
        ),
      ],
    );
  }
}
