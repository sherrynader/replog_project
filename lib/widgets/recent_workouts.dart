import 'package:flutter/material.dart';

import '../models/workout.dart';
import 'app_button.dart';
import 'app_card.dart';
import 'section_title.dart';
import 'workout_card.dart';

/// The user's latest workouts on Home, or a button to record the first one.
class RecentWorkouts extends StatelessWidget {
  const RecentWorkouts({
    super.key,
    required this.workouts,
    required this.onOpen,
    required this.onSeeAll,
    required this.onRecord,
  });

  /// Newest first. Only the first three are shown.
  final List<Workout> workouts;
  final ValueChanged<Workout> onOpen;
  final VoidCallback onSeeAll;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          title: 'My workouts',
          linkLabel: workouts.isEmpty ? null : 'See all',
          onTap: onSeeAll,
        ),
        if (workouts.isEmpty)
          _buildEmpty()
        else
          Column(
            spacing: 12,
            children: [
              for (final workout in workouts.take(3))
                WorkoutCard(workout: workout, onTap: () => onOpen(workout)),
            ],
          ),
      ],
    );
  }

  Widget _buildEmpty() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ListTile(
            contentPadding: EdgeInsets.zero, // the card already has padding
            leading: Icon(Icons.fitness_center_rounded),
            title: Text('No workouts yet'),
            subtitle: Text('Your last workouts show here.'),
          ),
          // The one orange button on Home
          const SizedBox(height: 8),
          AppButton(label: 'Record your first workout', onPressed: onRecord),
        ],
      ),
    );
  }
}
