import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/suggestion_rules.dart';
import 'package:replog/models/activity.dart';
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

  test('skips a muscle trained today or yesterday', () {
    final done = [
      // Arms has the fewest sets, but was trained yesterday
      workout(DateTime(2026, 12, 27), {'arms': 2}),
      workout(DateTime(2026, 12, 26), {
        'chest': 6,
        'back': 6,
        'legs': 4,
        'shoulders': 6,
        'core': 6,
      }),
    ];

    expect(leastTrainedMuscle(done, now: now), 'legs');
    expect(skippedResting(done, 'legs', now: now), ['arms']);
    expect(
      suggestionReason('legs', 4, isNewUser: false, resting: ['arms']),
      '4 of 10 leg sets in the last 7 days. Resting: arms',
    );
  });

  test('a muscle is rested again after two days', () {
    final done = [
      workout(DateTime(2026, 12, 26), {'chest': 3}),
    ];

    expect(isResting(done, 'chest', now: now), false);
  });

  test('when every muscle is resting, the fewest sets still wins', () {
    final done = workout(now, {
      'chest': 3,
      'back': 3,
      'legs': 2,
      'shoulders': 3,
      'arms': 3,
      'core': 3,
    });

    expect(leastTrainedMuscle([done], now: now), 'legs');
    expect(skippedResting([done], 'legs', now: now), isEmpty);
  });

  test('does not claim every muscle hit the target when one is resting', () {
    expect(
      suggestionReason('legs', 10, isNewUser: false, resting: ['arms']),
      'Legs is next. Resting: arms',
    );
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
    expect(repsForGoal('build_muscle'), 8);
    expect(repsForGoal('stay_fit'), 10);
    expect(repsForGoal('lose_weight'), 10);
    expect(repsForGoal(null), 10);
    expect(repsForGoal('stay_fit', ExerciseKind.hold), 1);

    expect(setsForLevel('beginner'), 2);
    expect(setsForLevel('intermediate'), 3);
    expect(setsForLevel('advanced'), 3);
    expect(setsForLevel(null), 2);
  });

  test('tells the kind of each starter exercise from its name', () {
    ExerciseKind kind(String name, [String muscle = 'chest']) =>
        exerciseKind(name, muscle);

    expect(kind('Bench press'), ExerciseKind.big);
    expect(kind('Walking lunge', 'legs'), ExerciseKind.big);
    expect(kind('Bench dip', 'arms'), ExerciseKind.big);
    expect(kind('Dumbbell fly'), ExerciseKind.small);
    expect(kind('Standing calf raise', 'legs'), ExerciseKind.small);
    expect(kind('Overhead triceps extension', 'arms'), ExerciseKind.small);
    expect(kind('Hanging knee raise', 'core'), ExerciseKind.core);
    expect(kind('Plank', 'core'), ExerciseKind.hold);
    expect(kind('My own move'), ExerciseKind.standard);
  });

  test('big lifts come first, with a step of about 5%', () {
    const moves = <ExerciseChoice>[
      (id: 'a', name: 'Standing calf raise', muscleGroup: 'legs'),
      (id: 'b', name: 'Squat', muscleGroup: 'legs'),
    ];
    final done = Workout(
      title: 'Test',
      workoutDate: DateTime(2026, 12, 20),
      durationMin: 30,
      exercises: [
        for (final move in moves)
          WorkoutExercise(
            exerciseId: move.id,
            exerciseName: move.name,
            muscleGroup: 'legs',
            sets: 3,
            reps: 20,
            weightKg: 20,
          ),
      ],
    );

    final picks = suggestWorkout(
      workouts: [done],
      library: moves,
      muscle: 'legs',
      level: 'intermediate',
      now: now,
    );

    expect(picks.map((p) => p.exerciseName), ['Squat', 'Standing calf raise']);
    expect(picks.map((p) => p.weightKg), [21, 21]);
  });

  test('knows what can be done at home, and says when little fits', () {
    expect(fitsHome('Dumbbells'), true);
    expect(fitsHome('Bodyweight'), true);
    expect(fitsHome(''), true);
    expect(fitsHome('Barbell'), false);
    expect(fitsHome('Cable machine'), false);

    expect(placeNote('back', 4, isAtHome: false), null);
    expect(
      placeNote('back', 1, isAtHome: true),
      'Only 1 back exercise fits home. Add your own in Exercises.',
    );
    expect(
      placeNote('legs', 0, isAtHome: true),
      'No leg exercises fit home yet. Add one in Exercises.',
    );
  });

  Activity activity(ActivityType type, int day, {int minutes = 30}) {
    return Activity(
      type: type,
      durationMin: minutes,
      activityDate: DateTime(2026, 12, day),
    );
  }

  test('only a long enough run or ride from today counts', () {
    String? after(List<Activity> done) => recentCardio(done, now: now);

    expect(after([activity(ActivityType.run, 28)]), 'run');
    expect(after([activity(ActivityType.cycle, 28)]), 'ride');
    expect(after([activity(ActivityType.run, 27)]), null); // yesterday
    expect(after([activity(ActivityType.run, 29)]), null); // tomorrow
    expect(after([activity(ActivityType.run, 28, minutes: 19)]), null);
    expect(after([activity(ActivityType.walk, 28)]), null);
    expect(after([activity(ActivityType.swim, 28)]), null);
  });

  test('a run rests the legs, and the reason says so', () {
    final done = [
      workout(DateTime(2026, 12, 24), {
        'chest': 12,
        'back': 11,
        'legs': 2,
        'shoulders': 12,
        'arms': 12,
        'core': 12,
      }),
    ];

    expect(leastTrainedMuscle(done, now: now), 'legs');
    expect(leastTrainedMuscle(done, now: now, cardio: 'run'), 'back');
    expect(legsRestAfter(done, 'run', now: now), 'run');
    expect(
      suggestionReason('back', 11, isNewUser: false, legsRestAfter: 'run'),
      'Back is next. Legs wait after your run today',
    );
    expect(
      choiceReason('legs', 2, after: 'ride'),
      'Your choice: 2 leg sets in the last 7 days. '
      'Your legs may feel weaker after your ride today',
    );
    // A new user starts with chest anyway, so there is nothing to explain
    expect(legsRestAfter([], 'run', now: now), null);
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

  test('adds reps first, then about 5% more weight', () {
    WorkoutExercise done({int sets = 3, int reps = 10, double kg = 40}) {
      return WorkoutExercise(
        exerciseName: 'Squat',
        muscleGroup: 'legs',
        sets: sets,
        reps: reps,
        weightKg: kg,
      );
    }

    ({int reps, double weightKg}) next(WorkoutExercise? last) =>
        nextTarget(last, sets: 3, reps: 8);

    expect(next(null), (reps: 8, weightKg: 0.0));
    expect(next(done(reps: 8)), (reps: 9, weightKg: 40.0));
    expect(next(done(reps: 10)), (reps: 8, weightKg: 42.0));
    // A missed set gets no extra rep and no extra weight
    expect(next(done(sets: 2)), (reps: 10, weightKg: 40.0));
    expect(next(done(reps: 5)), (reps: 8, weightKg: 40.0));
    expect(next(done(reps: 12, kg: 0)), (reps: 13, weightKg: 0.0));

    expect(weightStep(10), 1);
    expect(weightStep(30), 1.5);
    expect(weightStep(100), 5);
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
    expect(picks.first.reps, 8);
    expect(picks.first.weightKg, 0);
  });

  /// A workout with these chest exercises, by their number in library().
  Workout chestDay(DateTime date, List<int> numbers) {
    return Workout(
      title: 'Test',
      workoutDate: date,
      durationMin: 30,
      exercises: [
        for (final number in numbers)
          WorkoutExercise(
            exerciseId: 'chest-$number',
            exerciseName: 'chest $number',
            muscleGroup: 'chest',
            sets: 3,
            reps: 10,
            weightKg: 20,
          ),
      ],
    );
  }

  List<String> ids(List<Workout> done) => [
    for (final choice in rotateExercises(done, library('chest'))) choice.id,
  ];

  test('brings in the exercise that was left out last time', () {
    final done = [
      chestDay(DateTime(2026, 12, 20), [1, 2, 3, 4]),
    ];

    expect(ids(done), ['chest-1', 'chest-2', 'chest-3', 'chest-5']);
  });

  test('keeps three familiar exercises and changes one', () {
    final done = [
      chestDay(DateTime(2026, 12, 14), [1, 2, 3, 4]),
      chestDay(DateTime(2026, 12, 20), [1, 2, 3, 5]),
    ];

    // 4 waited longest, then 3 comes before 5 in the library
    expect(ids(done), ['chest-1', 'chest-2', 'chest-3', 'chest-4']);
  });

  test('suggests every exercise when there are four or fewer', () {
    final picks = rotateExercises([], library('chest').take(3).toList());

    expect(picks.length, 3);
  });

  test('a swapped exercise is replaced, and comes back on the next swap', () {
    List<String> shown(List<String> skipped) => [
      for (final pick in suggestWorkout(
        workouts: [],
        library: library('chest'),
        muscle: 'chest',
        skipped: skipped,
        now: now,
      ))
        pick.exerciseId!,
    ];

    final once = swapOut([], 'chest-1', library('chest'));
    expect(shown(once), ['chest-2', 'chest-3', 'chest-4', 'chest-5']);

    final twice = swapOut(once, 'chest-2', library('chest'));
    expect(shown(twice), ['chest-1', 'chest-3', 'chest-4', 'chest-5']);
  });

  test('nothing is swapped out when there are only four', () {
    final four = library('chest').take(4).toList();

    expect(swapOut([], 'chest-1', four), isEmpty);
  });

  test('suggests nothing when the library has no exercise for the group', () {
    final picks = suggestWorkout(
      workouts: [],
      library: library('back'),
      now: now,
    );

    expect(picks, isEmpty);
  });

  test('words the reason for each case', () {
    expect(suggestionReason('chest', 0, isNewUser: true), 'Start with chest');
    expect(
      suggestionReason('legs', 0, isNewUser: false),
      'Time for your first leg sets',
    );
    expect(
      suggestionReason('legs', 0, isNewUser: false, daysSince: 16),
      'Time for legs: last trained 16 days ago',
    );
    expect(
      suggestionReason('arms', 1, isNewUser: false),
      '1 of 10 arm sets in the last 7 days',
    );
    expect(
      suggestionReason('shoulders', 3, isNewUser: false),
      '3 of 10 shoulder sets in the last 7 days',
    );
    expect(
      suggestionReason('legs', 10, isNewUser: false),
      'All muscles hit 10 sets. Legs has the fewest',
    );
  });
}
