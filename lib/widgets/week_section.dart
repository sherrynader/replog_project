import 'package:flutter/material.dart';

import '../core/app_dates.dart';
import '../models/workout.dart';
import 'workout_card.dart';

/// The title of a week: This week, Last week or its date.
String weekTitle(DateTime weekStart) {
  final thisWeek = startOfWeek(DateTime.now());
  // Any day of last week works here, so go back one day from Saturday
  final lastWeek = startOfWeek(
    DateTime(thisWeek.year, thisWeek.month, thisWeek.day - 1),
  );

  if (weekStart == thisWeek) return 'This week';
  if (weekStart == lastWeek) return 'Last week';
  return 'Week of ${formatDate(weekStart)}';
}

/// A title, such as This week, with its workouts under it.
class WeekSection extends StatelessWidget {
  const WeekSection({
    super.key,
    required this.title,
    required this.workouts,
    required this.onWorkoutTap,
  });

  final String title;
  final List<Workout> workouts;
  final void Function(Workout workout) onWorkoutTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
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
