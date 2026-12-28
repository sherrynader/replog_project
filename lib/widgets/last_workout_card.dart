import 'package:flutter/material.dart';

import '../core/app_dates.dart';
import '../models/workout.dart';

/// The latest workout, or a hint when there is none yet.
class LastWorkoutCard extends StatelessWidget {
  const LastWorkoutCard({super.key, required this.workout});

  final Workout? workout;

  @override
  Widget build(BuildContext context) {
    final last = workout;

    return Card(
      child: ListTile(
        leading: const Icon(Icons.fitness_center_rounded),
        title: Text(last?.title ?? 'No workouts yet'),
        subtitle: Text(
          last == null
              ? 'Your last workout shows here.'
              : 'Last workout, ${formatDate(last.workoutDate)}, '
                    '${last.durationMin} min',
        ),
      ),
    );
  }
}
