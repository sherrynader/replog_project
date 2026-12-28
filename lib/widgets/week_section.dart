import 'package:flutter/material.dart';

import '../core/app_dates.dart';
import '../models/workout.dart';
import 'workout_card.dart';

/// A week title, such as This week, with the workouts of that week under it.
class WeekSection extends StatelessWidget {
  const WeekSection({
    super.key,
    required this.weekStart,
    required this.workouts,
    required this.onWorkoutTap,
  });

  final DateTime weekStart;
  final List<Workout> workouts;
  final void Function(Workout workout) onWorkoutTap;

  String get _title {
    final thisWeek = startOfWeek(DateTime.now());
    // Any day of last week works here, so go back one day from Saturday
    final lastWeek = startOfWeek(
      DateTime(thisWeek.year, thisWeek.month, thisWeek.day - 1),
    );

    if (weekStart == thisWeek) return 'This week';
    if (weekStart == lastWeek) return 'Last week';
    return 'Week of ${formatDate(weekStart)}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _title,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        for (final workout in workouts)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: WorkoutCard(
              workout: workout,
              onTap: () => onWorkoutTap(workout),
            ),
          ),
        const SizedBox(height: 4),
      ],
    );
  }
}
