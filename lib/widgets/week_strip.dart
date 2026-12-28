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
    final textTheme = Theme.of(context).textTheme;
    final start = startOfWeek(DateTime.now());

    return AppCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < 7; i++)
            _buildDay(
              textTheme,
              letters[i],
              DateTime(start.year, start.month, start.day + i),
            ),
        ],
      ),
    );
  }

  Widget _buildDay(TextTheme textTheme, String letter, DateTime day) {
    final isDone = workoutDates.any((date) => isToday(date, now: day));

    return Column(
      children: [
        Text(
          letter,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 8),
        CircleAvatar(
          radius: 16,
          backgroundColor: isDone ? AppColors.orange : AppColors.background,
          child: Text('${day.day}', style: textTheme.bodyMedium),
        ),
      ],
    );
  }
}
