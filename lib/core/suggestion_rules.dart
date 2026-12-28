import '../models/workout.dart';
import '../models/workout_exercise.dart';

/// The rules behind the suggested workout.

/// The order settles a tie that the rest days cannot.
const List<String> muscleGroups = [
  'chest',
  'back',
  'legs',
  'shoulders',
  'arms',
  'core',
];

/// The workout title for a muscle group, such as Leg day.
String dayTitle(String muscle) {
  const names = {
    'chest': 'Chest',
    'back': 'Back',
    'legs': 'Leg',
    'shoulders': 'Shoulder',
    'arms': 'Arm',
    'core': 'Core',
  };
  return '${names[muscle] ?? 'Workout'} day';
}

/// Sets per muscle to aim for in 7 days: a common muscle-building target.
const int weeklySetTarget = 10;

/// Why a muscle was chosen. [sets] is what it got in the last 7 days.
/// [daysSince] is from daysSinceTrained(), and [resting] from skippedResting().
String suggestionReason(
  String muscle,
  int sets, {
  required bool isNewUser,
  int? daysSince,
  List<String> resting = const [],
}) {
  if (isNewUser) return 'Start with $muscle';
  if (resting.isEmpty) return _setsReason(muscle, sets, daysSince);

  // "All muscles hit the target" would be wrong when a skipped one has not
  final first = sets >= weeklySetTarget
      ? '${_capital(muscle)} is next'
      : _setsReason(muscle, sets, daysSince);
  return '$first. Resting: ${resting.join(', ')}';
}

String _capital(String word) => word[0].toUpperCase() + word.substring(1);

String _setsReason(String muscle, int sets, int? daysSince) {
  if (sets >= weeklySetTarget) {
    return 'All muscles hit $weeklySetTarget sets. '
        '${_capital(muscle)} has the fewest';
  }
  // Said as what is next or done so far, never as what was missed
  if (sets == 0) {
    if (daysSince == null) {
      return 'Time for your first ${_setWord(muscle)} sets';
    }
    return 'Time for $muscle: last trained $daysSince days ago';
  }
  final word = _setWord(muscle);
  return '$sets of $weeklySetTarget $word sets in the last 7 days';
}

/// The line shown when the user picks a muscle other than the suggestion.
String choiceReason(String muscle, int sets) {
  return 'Your choice: ${_countSets(muscle, sets)} in the last 7 days';
}

// We say "leg sets" and "arm sets", not "legs sets"
String _setWord(String muscle) {
  return dayTitle(muscle).replaceAll(' day', '').toLowerCase();
}

String _countSets(String muscle, int sets) {
  return '$sets ${_setWord(muscle)} ${sets == 1 ? 'set' : 'sets'}';
}

/// An exercise from the library that can be suggested.
typedef ExerciseChoice = ({String id, String name, String muscleGroup});

/// The sets done for each muscle group in the last [days] days, with today.
Map<String, int> recentSets(
  List<Workout> workouts, {
  int days = 7,
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final firstDay = DateTime(today.year, today.month, today.day - (days - 1));
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  final Map<String, int> sets = {for (final muscle in muscleGroups) muscle: 0};

  for (final workout in workouts) {
    final date = workout.workoutDate;
    if (date.isBefore(firstDay) || !date.isBefore(tomorrow)) continue;

    for (final exercise in workout.exercises) {
      final current = sets[exercise.muscleGroup];
      if (current != null) {
        sets[exercise.muscleGroup] = current + exercise.sets;
      }
    }
  }
  return sets;
}

/// Whole days since [muscle] was last trained, or null if never.
int? daysSinceTrained(List<Workout> workouts, String muscle, {DateTime? now}) {
  final today = now ?? DateTime.now();
  int? fewest;

  for (final workout in workouts) {
    if (!workout.exercises.any((item) => item.muscleGroup == muscle)) continue;

    // Counted in UTC, so a clock change cannot lose a day
    final date = workout.workoutDate;
    final days = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
    if (days >= 0 && (fewest == null || days < fewest)) fewest = days;
  }
  return fewest;
}

/// A muscle trained today or yesterday needs rest before it is suggested.
const int restDays = 2;

bool isResting(List<Workout> workouts, String muscle, {DateTime? now}) {
  final days = daysSinceTrained(workouts, muscle, now: now);
  return days != null && days < restDays;
}

/// The muscles passed over for [chosen]: still resting, with fewer sets.
List<String> skippedResting(
  List<Workout> workouts,
  String chosen, {
  DateTime? now,
}) {
  final sets = recentSets(workouts, now: now);
  return [
    for (final muscle in muscleGroups)
      if (sets[muscle]! < sets[chosen]! &&
          isResting(workouts, muscle, now: now))
        muscle,
  ];
}

/// The rested muscle group with the fewest recent sets. A tie goes to the one
/// that has rested longest, then to the first in the list. When every muscle
/// is resting, all of them are compared.
String leastTrainedMuscle(List<Workout> workouts, {DateTime? now}) {
  final sets = recentSets(workouts, now: now);

  // Never trained counts as the longest rest of all
  double rest(String muscle) {
    final days = daysSinceTrained(workouts, muscle, now: now);
    return days?.toDouble() ?? double.infinity;
  }

  final rested = [
    for (final muscle in muscleGroups)
      if (!isResting(workouts, muscle, now: now)) muscle,
  ];
  final candidates = rested.isEmpty ? muscleGroups : rested;

  var least = candidates.first;
  for (final muscle in candidates) {
    final isFewer = sets[muscle]! < sets[least]!;
    final isLongerRested =
        sets[muscle] == sets[least] && rest(muscle) > rest(least);
    if (isFewer || isLongerRested) least = muscle;
  }
  return least;
}

/// Reps come from the user's goal. Without a goal, it counts as stay fit.
int repsForGoal(String? fitnessGoal) {
  switch (fitnessGoal) {
    case 'build_muscle':
      return 10;
    case 'lose_weight':
      return 15;
    default:
      return 12;
  }
}

/// Sets come from the user's level. Without a level, it counts as beginner.
int setsForLevel(String? level) {
  switch (level) {
    case 'intermediate':
      return 3;
    case 'advanced':
      return 4;
    default:
      return 2;
  }
}

/// The exercise as it was done the latest time, or null if never.
WorkoutExercise? lastDone(List<Workout> workouts, String exerciseId) {
  DateTime? latest;
  WorkoutExercise? result;

  for (final workout in workouts) {
    if (latest != null && !workout.workoutDate.isAfter(latest)) continue;

    for (final exercise in workout.exercises) {
      if (exercise.exerciseId == exerciseId) {
        latest = workout.workoutDate;
        result = exercise;
        break;
      }
    }
  }
  return result;
}

/// How much weight is added when the last time reached today's target.
const double weightStepKg = 2.5;

/// Last weight, plus a step when its sets and reps reached [sets] and [reps].
/// 0 when never done, or when done without added weight.
double nextWeight(
  WorkoutExercise? last, {
  required int sets,
  required int reps,
}) {
  if (last == null || last.weightKg == 0) return 0;
  final isReady = last.sets >= sets && last.reps >= reps;
  return isReady ? last.weightKg + weightStepKg : last.weightKg;
}

/// The day the exercise was last done, or null if never.
DateTime? lastDoneDate(List<Workout> workouts, String exerciseId) {
  DateTime? latest;

  for (final workout in workouts) {
    if (!workout.exercises.any((item) => item.exerciseId == exerciseId)) {
      continue;
    }
    final date = workout.workoutDate;
    if (latest == null || date.isAfter(latest)) latest = date;
  }
  return latest;
}

/// Up to 4 of [choices], in library order: the 2 done most recently stay, so
/// their weight can go up. The rest are those waiting longest, never done
/// first. A tie goes to the first in the library.
List<ExerciseChoice> rotateExercises(
  List<Workout> workouts,
  List<ExerciseChoice> choices,
) {
  final dates = {
    for (final choice in choices) choice.id: lastDoneDate(workouts, choice.id),
  };
  // Where each one is in the library, to settle ties
  final order = {for (final (index, item) in choices.indexed) item.id: index};
  int byLibrary(ExerciseChoice a, ExerciseChoice b) =>
      order[a.id]!.compareTo(order[b.id]!);

  final done = choices.where((choice) => dates[choice.id] != null).toList()
    ..sort((a, b) {
      final newest = dates[b.id]!.compareTo(dates[a.id]!);
      return newest != 0 ? newest : byLibrary(a, b);
    });
  final familiar = done.take(2).toList();

  final others = choices.where((choice) => !familiar.contains(choice)).toList()
    ..sort((a, b) {
      final first = dates[a.id];
      final second = dates[b.id];
      if (first == null || second == null) {
        if (first == second) return byLibrary(a, b);
        return first == null ? -1 : 1;
      }
      final oldest = first.compareTo(second);
      return oldest != 0 ? oldest : byLibrary(a, b);
    });

  return [...familiar, ...others.take(4 - familiar.length)]..sort(byLibrary);
}

/// The swapped-out ids after the user also swaps out [id]. There are never more
/// than the muscle can spare and still show 4, so the oldest one comes back.
List<String> swapOut(
  List<String> skipped,
  String id,
  List<ExerciseChoice> library,
) {
  final muscle = library.firstWhere((choice) => choice.id == id).muscleGroup;
  final group = {
    for (final choice in library)
      if (choice.muscleGroup == muscle) choice.id,
  };
  final spare = group.length > 4 ? group.length - 4 : 0;

  final result = [...skipped, id];
  while (result.where(group.contains).length > spare) {
    result.remove(result.firstWhere(group.contains));
  }
  return result;
}

/// Up to 4 exercises for [muscle], or for the least-trained group when it is
/// left out. The [skipped] ids were swapped out by the user. Empty when the library has none for that group.
List<WorkoutExercise> suggestWorkout({
  required List<Workout> workouts,
  required List<ExerciseChoice> library,
  String? fitnessGoal,
  String? level,
  String? muscle,
  List<String> skipped = const [],
  DateTime? now,
}) {
  final group = muscle ?? leastTrainedMuscle(workouts, now: now);
  final choices = library.where(
    (choice) => choice.muscleGroup == group && !skipped.contains(choice.id),
  );
  final sets = setsForLevel(level);
  final reps = repsForGoal(fitnessGoal);

  return [
    for (final choice in rotateExercises(workouts, choices.toList()))
      WorkoutExercise(
        exerciseId: choice.id,
        exerciseName: choice.name,
        muscleGroup: group,
        sets: sets,
        reps: reps,
        weightKg: nextWeight(
          lastDone(workouts, choice.id),
          sets: sets,
          reps: reps,
        ),
      ),
  ];
}
