import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/suggestion_rules.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/models/workout_exercise.dart';

Workout workout(DateTime date, Map<String, int> setsByMuscle, {double kg = 0}) {
  return Workout(
    title: 'Test',
    workoutDate: date,
    durationMin: 30,
    exercises: [
      for (final entry in setsByMuscle.entries)
        WorkoutExercise(
          exerciseId: '${entry.key}-1',
          exerciseName: entry.key,
          muscleGroup: entry.key,
          sets: entry.value,
          reps: 10,
          weightKg: kg,
        ),
    ],
  );
}

/// Five exercises for one muscle group.
List<ExerciseChoice> library(String muscle) => [
  for (var i = 1; i <= 5; i++)
    (id: '$muscle-$i', name: '$muscle $i', muscleGroup: muscle),
];

void main() {
  final now = DateTime(2026, 12, 28, 10);

  test('a new user gets chest, the first in the list', () {
    expect(leastTrainedMuscle([], now: now), 'chest');
  });

  test('picks the muscle with the fewest sets', () {
    final done = workout(now, {
      'chest': 3,
      'back': 3,
      'legs': 2,
      'shoulders': 3,
      'arms': 3,
      'core': 3,
    });

    expect(leastTrainedMuscle([done], now: now), 'legs');
  });

  test('a tie goes to the muscle rested longest', () {
    final done = [
      workout(DateTime(2026, 12, 27), {
        'chest': 3,
        'back': 3,
        'shoulders': 3,
        'arms': 3,
      }),
      workout(DateTime(2026, 12, 19), {'legs': 3}), // 9 days ago
      workout(DateTime(2026, 12, 12), {'core': 3}), // 16 days ago
    ];

    expect(daysSinceTrained(done, 'legs', now: now), 9);
    expect(daysSinceTrained(done, 'core', now: now), 16);
    expect(leastTrainedMuscle(done, now: now), 'core');
  });

  test('a never trained muscle beats one trained long ago', () {
    final done = [
      workout(DateTime(2026, 1, 1), {'chest': 3}),
    ];

    expect(daysSinceTrained(done, 'back', now: now), null);
    expect(leastTrainedMuscle(done, now: now), 'back');
  });

  test('counts today and the 6 days before only', () {
    final sets = recentSets([
      workout(DateTime(2026, 12, 22), {'chest': 3}), // 6 days ago
      workout(DateTime(2026, 12, 21), {'back': 3}), // 7 days ago
      workout(DateTime(2026, 12, 29), {'legs': 3}), // tomorrow
    ], now: now);

    expect(sets['chest'], 3);
    expect(sets['back'], 0);
    expect(sets['legs'], 0);
  });

  test('reps follow the goal and sets follow the level', () {
    expect(repsForGoal('build_muscle'), 10);
    expect(repsForGoal('stay_fit'), 12);
    expect(repsForGoal('lose_weight'), 15);
    expect(repsForGoal(null), 12);

    expect(setsForLevel('beginner'), 2);
    expect(setsForLevel('intermediate'), 3);
    expect(setsForLevel('advanced'), 4);
    expect(setsForLevel(null), 2);
  });

  test('finds the latest time, whatever the list order', () {
    final workouts = [
      workout(DateTime(2026, 12, 1), {'chest': 3}, kg: 20),
      workout(DateTime(2026, 12, 20), {'chest': 3}, kg: 25),
      workout(DateTime(2026, 12, 10), {'chest': 3}, kg: 30),
    ];

    expect(lastDone(workouts, 'chest-1')?.weightKg, 25);
    expect(lastDone(workouts, 'unknown'), null);
  });

  test('adds 2.5 kg only when sets and reps reached the target', () {
    WorkoutExercise done({int sets = 3, int reps = 10, double kg = 30}) {
      return WorkoutExercise(
        exerciseName: 'Squat',
        muscleGroup: 'legs',
        sets: sets,
        reps: reps,
        weightKg: kg,
      );
    }

    expect(nextWeight(done(), sets: 3, reps: 10), 32.5);
    expect(nextWeight(done(sets: 2), sets: 3, reps: 10), 30);
    expect(nextWeight(done(reps: 9), sets: 3, reps: 10), 30);
    expect(nextWeight(done(kg: 0), sets: 3, reps: 10), 0);
    expect(nextWeight(null, sets: 3, reps: 10), 0);
  });

  test('suggests four exercises of the least-trained group', () {
    final picks = suggestWorkout(
      workouts: [],
      library: [...library('back'), ...library('chest')],
      fitnessGoal: 'build_muscle',
      level: 'intermediate',
      now: now,
    );

    expect(picks.map((p) => p.exerciseId), [
      'chest-1',
      'chest-2',
      'chest-3',
      'chest-4',
    ]);
    expect(picks.first.sets, 3);
    expect(picks.first.reps, 10);
    expect(picks.first.weightKg, 0);
  });

  test('suggests nothing when the library has no exercise for the group', () {
    final picks = suggestWorkout(
      workouts: [],
      library: library('back'),
      now: now,
    );

    expect(picks, isEmpty);
  });
}
