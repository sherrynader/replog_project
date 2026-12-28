import 'package:flutter/material.dart';

import '../core/app_dates.dart';
import '../models/workout.dart';

/// The latest workout, or a button to record the first one.
class LastWorkoutCard extends StatelessWidget {
  const LastWorkoutCard({
    super.key,
    required this.workout,
    required this.onRecord,
  });

  final Workout? workout;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final last = workout;

    final tile = ListTile(
      leading: const Icon(Icons.fitness_center_rounded),
      title: Text(last?.title ?? 'No workouts yet'),
      subtitle: Text(
        last == null
            ? 'Your last workout shows here.'
            : 'Last workout, ${formatDate(last.workoutDate)}, '
                  '${last.durationMin} min',
      ),
    );

    if (last != null) return Card(child: tile);

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tile,
          // The one orange button on Home
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: FilledButton(
              onPressed: onRecord,
              child: const Text('Record your first workout'),
            ),
          ),
        ],
      ),
    );
  }
}
