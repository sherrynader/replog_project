import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/list_state.dart';
import '../../core/progress_stats.dart';
import '../../core/suggestion_rules.dart';
import '../../models/workout.dart';
import '../../models/workout_exercise.dart';

/// Temporary made-up data, until the other members' providers can be used.
/// Delete this file when each provider below has been replaced:
///   sampleWorkoutsProvider   -> workoutsProvider (Member 3)
///   sampleActivitiesProvider -> activitiesProvider (Member 4)
///   sampleWaterProvider      -> waterLogsProvider (Member 4)
///   sampleGoalProvider       -> goalsProvider (Member 4)
///   sampleLibraryProvider    -> exercisesProvider (Member 2)
///   sampleProfileProvider    -> profileProvider (Member 1)

/// [days] before today, so the numbers never go out of date.
DateTime _daysAgo(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days);
}

Workout _workout(int daysAgo, String title, int min, List<String> muscles) {
  return Workout(
    id: '$daysAgo',
    title: title,
    workoutDate: _daysAgo(daysAgo),
    durationMin: min,
    exercises: [
      for (final muscle in muscles)
        WorkoutExercise(
          exerciseId: '$muscle-1',
          exerciseName: _names[muscle]!.first,
          muscleGroup: muscle,
          sets: 3,
          reps: 10,
          weightKg: muscle == 'core' ? 0 : 30,
        ),
    ],
  );
}

const Map<String, List<String>> _names = {
  'chest': ['Bench press', 'Push-up', 'Chest fly', 'Incline press', 'Dips'],
  'back': ['Seated row', 'Pull-up', 'Lat pulldown', 'Deadlift', 'Back raise'],
  'legs': ['Squat', 'Lunge', 'Leg press', 'Leg curl', 'Calf raise'],
  'shoulders': [
    'Shoulder press',
    'Lateral raise',
    'Front raise',
    'Shrug',
    'Face pull',
  ],
  'arms': [
    'Biceps curl',
    'Triceps dip',
    'Hammer curl',
    'Pushdown',
    'Wrist curl',
  ],
  'core': ['Plank', 'Crunch', 'Leg raise', 'Russian twist', 'Side plank'],
};

final sampleWorkoutsProvider = Provider<ListState<Workout>>(
  (ref) => ListState(
    items: [
      _workout(0, 'Push day', 45, ['chest', 'shoulders']),
      _workout(2, 'Back and arms', 50, ['back', 'arms']),
      _workout(9, 'Core session', 20, ['core']),
      _workout(16, 'Leg day', 40, ['legs']),
    ],
  ),
);

final sampleActivitiesProvider = Provider<List<DatedMinutes>>(
  (ref) => [
    (date: _daysAgo(0), minutes: 42),
    (date: _daysAgo(8), minutes: 30),
  ],
);

final sampleWaterProvider = Provider<List<DatedWater>>(
  (ref) => [(date: _daysAgo(0), ml: 750), (date: _daysAgo(0), ml: 500)],
);

/// The top goal: workouts in one week. Null when the user has none.
final sampleGoalProvider = Provider<int?>((ref) => 4);

final sampleLibraryProvider = Provider<List<ExerciseChoice>>(
  (ref) => [
    for (final entry in _names.entries)
      for (var i = 0; i < entry.value.length; i++)
        (
          id: '${entry.key}-${i + 1}',
          name: entry.value[i],
          muscleGroup: entry.key,
        ),
  ],
);

typedef SampleProfile = ({String name, String? fitnessGoal, String? level});

final sampleProfileProvider = Provider<SampleProfile>(
  (ref) => (name: 'Sara', fitnessGoal: 'build_muscle', level: 'beginner'),
);

/// Daily water and weekly active minute targets, from goalsProvider later.
final sampleWaterTargetProvider = Provider<int>((ref) => 2000);
final sampleMinutesTargetProvider = Provider<int>((ref) => 200);

/// The target weight in kg, from goalsProvider later. Null when there is none.
final sampleTargetWeightProvider = Provider<double?>((ref) => 58);
