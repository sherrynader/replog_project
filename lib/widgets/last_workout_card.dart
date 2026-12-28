import 'package:flutter/material.dart';

import '../core/app_dates.dart';
import '../models/workout.dart';
import 'app_button.dart';
import 'app_card.dart';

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
      contentPadding: EdgeInsets.zero, // the card already has padding
      leading: const Icon(Icons.fitness_center_rounded),
      title: Text(last?.title ?? 'No workouts yet'),
      subtitle: Text(
        last == null
            ? 'Your last workout shows here.'
            : 'Last workout, ${formatDate(last.workoutDate)}, '
                  '${last.durationMin} min',
      ),
    );

    if (last != null) return AppCard(child: tile);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tile,
          // The one orange button on Home
          const SizedBox(height: 8),
          AppButton(label: 'Record your first workout', onPressed: onRecord),
        ],
      ),
    );
  }
}
