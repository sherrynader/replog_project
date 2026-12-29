import '../models/activity.dart';
import '../models/workout.dart';
import '../models/workout_exercise.dart';

/// The rules behind the suggested workout. Where a number rests on research,
/// the study is named by its PubMed id, the number in its web address. Where
/// it does not, the comment says it is our own choice.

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

/// Sets per muscle to aim for in 7 days. 10 or more builds more muscle than
/// fewer: American College of Sports Medicine, 2026 (41843416).
const int weeklySetTarget = 10;

/// Why a muscle was chosen. [sets] is what it got in the last 7 days.
/// [daysSince] is from daysSinceTrained(), and [resting] from skippedResting().
String suggestionReason(
  String muscle,
  int sets, {
  required bool isNewUser,
  int? daysSince,
  List<String> resting = const [],
  String? legsRestAfter,
}) {
  if (isNewUser) return 'Start with $muscle';

  // "All muscles hit the target" would be wrong when a skipped one has not
  final isSkipping = resting.isNotEmpty || legsRestAfter != null;
  final first = isSkipping && sets >= weeklySetTarget
      ? '${_capital(muscle)} is next'
      : _setsReason(muscle, sets, daysSince);

  return [
    first,
    if (resting.isNotEmpty) 'Resting: ${resting.join(', ')}',
    if (legsRestAfter != null) 'Legs wait after your $legsRestAfter today',
  ].join('. ');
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
/// [after] is today's run or ride, which the legs may still feel.
String choiceReason(String muscle, int sets, {String? after}) {
  final reason = 'Your choice: ${_countSets(muscle, sets)} in the last 7 days';
  if (after == null || muscle != 'legs') return reason;
  return '$reason. Your legs may feel weaker after your $after today';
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

/// True when the equipment of an exercise is something people have at home.
/// No equipment written counts too, as on an exercise the user added.
bool fitsHome(String equipment) {
  final text = equipment.trim().toLowerCase();
  const atHome = ['dumbbell', 'bodyweight', 'kettlebell', 'band', 'none'];
  return text.isEmpty || atHome.any(text.contains);
}

/// The line under the Gym or Home choice, or null when there is nothing to
/// add. [count] is how many exercises are shown.
String? placeNote(String muscle, int count, {required bool isAtHome}) {
  final word = _setWord(muscle);
  if (!isAtHome) return count == 0 ? 'No exercises to suggest yet.' : null;
  if (count == 0) {
    return 'No $word exercises fit home yet. Add one in Exercises.';
  }
  if (count >= 4) return 'Dumbbell and bodyweight moves only.';
  final found = count == 1 ? 'exercise fits' : 'exercises fit';
  return 'Only $count $word $found home. Add your own in Exercises.';
}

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

/// A muscle trained today or yesterday rests before it is suggested. Strength
/// can take 24 to 72 hours to come back (28965198, 30779596), and waiting costs
/// no growth when the weekly sets are the same (30558493).
const int restDays = 2;

bool isResting(List<Workout> workouts, String muscle, {DateTime? now}) {
  final days = daysSinceTrained(workouts, muscle, now: now);
  return days != null && days < restDays;
}

/// A shorter run or ride is not counted. The 20 minutes is our own choice.
const int tiringCardioMinutes = 20;

/// 'run' or 'ride' when one that can tire the legs was done today, else null.
/// Cardio lowers leg strength for a while afterwards (34878640), but over weeks
/// it does not reduce muscle or strength gains (34757594), so only today counts.
String? recentCardio(List<Activity> activities, {DateTime? now}) {
  const words = {ActivityType.run: 'run', ActivityType.cycle: 'ride'};
  final today = now ?? DateTime.now();

  for (final activity in activities) {
    final date = activity.activityDate;
    final isToday =
        date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
    if (isToday && activity.durationMin >= tiringCardioMinutes) {
      final word = words[activity.type];
      if (word != null) return word;
    }
  }
  return null;
}

/// [cardio] when it is the reason legs are not suggested, else null.
String? legsRestAfter(List<Workout> workouts, String? cardio, {DateTime? now}) {
  if (cardio == null) return null;
  return leastTrainedMuscle(workouts, now: now) == 'legs' ? cardio : null;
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
/// is resting, all of them are compared. After [cardio], legs are left out.
/// [except] is left out too, which gives the second best muscle.
String leastTrainedMuscle(
  List<Workout> workouts, {
  DateTime? now,
  String? cardio,
  String? except,
}) {
  final sets = recentSets(workouts, now: now);

  // Never trained counts as the longest rest of all
  double rest(String muscle) {
    final days = daysSinceTrained(workouts, muscle, now: now);
    return days?.toDouble() ?? double.infinity;
  }

  final fresh = [
    for (final muscle in muscleGroups)
      if (muscle != except && (cardio == null || muscle != 'legs')) muscle,
  ];
  final rested = [
    for (final muscle in fresh)
      if (!isResting(workouts, muscle, now: now)) muscle,
  ];
  final candidates = rested.isEmpty ? fresh : rested;

  var least = candidates.first;
  for (final muscle in candidates) {
    final isFewer = sets[muscle]! < sets[least]!;
    final isLongerRested =
        sets[muscle] == sets[least] && rest(muscle) > rest(least);
    if (isFewer || isLongerRested) least = muscle;
  }
  return least;
}

/// What an exercise is like, told from its name. A big lift uses several
/// muscles, a small one uses one, and a hold is kept still. Any other name,
/// such as one the user added, is standard.
enum ExerciseKind { big, standard, small, core, hold }

final _holdNames = RegExp(r'\b(plank|hold|wall sit)');
final _smallNames = RegExp(
  r'\b(raise|fly|curl|extension|pushdown|crossover|kickback|face pull)',
);
final _bigNames = RegExp(
  r'\b(press|squat|deadlift|row|pull-?up|chin-?up|pulldown|push-?up|lunge|'
  r'dip|thrust)',
);

ExerciseKind exerciseKind(String name, String muscleGroup) {
  final lower = name.toLowerCase();
  if (_holdNames.hasMatch(lower)) return ExerciseKind.hold;
  if (muscleGroup == 'core') return ExerciseKind.core;
  // Small first: a calf raise is small whatever else its name says
  if (_smallNames.hasMatch(lower)) return ExerciseKind.small;
  if (_bigNames.hasMatch(lower)) return ExerciseKind.big;
  return ExerciseKind.standard;
}

/// The fewest reps to aim for, from the user's goal. 8 to 12 suits beginners
/// (19204579), and muscle grows much the same from heavier or lighter weights
/// (28834797), so no goal gets very high reps. A hold is 1 rep, held still.
int repsForGoal(
  String? fitnessGoal, [
  ExerciseKind kind = ExerciseKind.standard,
]) {
  if (kind == ExerciseKind.hold) return 1;
  return fitnessGoal == 'build_muscle' ? 8 : 10;
}

/// Sets of each exercise, from the user's level: 2 to 3 builds strength
/// (41843416). Without a level, it counts as beginner.
int setsForLevel(String? level) {
  return level == 'intermediate' || level == 'advanced' ? 3 : 2;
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

/// How far above the fewest reps to go before the weight goes up (19204579).
const int extraReps = 2;

/// The most reps to work up to without added weight. Our own choice.
const int mostBodyweightReps = 30;

/// About 5% more, inside the advised 2 to 10% (19204579). It is rounded to the
/// half kg and is at least 1 kg, because smaller plates are rare.
double weightStep(double weightKg) {
  final halves = (weightKg * 0.05 * 2).round() / 2;
  return halves < 1 ? 1 : halves;
}

/// What to aim for next time: first more reps with the same weight, then more
/// weight with fewer reps. Both ways build muscle and strength (36199287).
/// [reps] is the fewest to aim for.
({int reps, double weightKg}) nextTarget(
  WorkoutExercise? last, {
  required int sets,
  required int reps,
}) {
  if (last == null) return (reps: reps, weightKg: 0);

  final most = last.weightKg == 0 ? mostBodyweightReps : reps + extraReps;
  final didAllSets = last.sets >= sets;
  if (didAllSets && last.weightKg > 0 && last.reps >= most) {
    return (reps: reps, weightKg: last.weightKg + weightStep(last.weightKg));
  }
  // One more rep, once every set was done
  final next = didAllSets ? last.reps + 1 : last.reps;
  return (reps: next.clamp(reps, most), weightKg: last.weightKg);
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

/// Up to 4 of [choices], in library order: the 3 done most recently stay, so
/// they can get heavier, and 1 changes. Some planned change helps, but changing
/// too often can hold gains back (35438660). Keeping 3 is our own choice. The
/// new one has waited longest, never done first.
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
  final familiar = done.take(3).toList();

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

// Big lifts go first: strength grows most in what is done first, and muscle
// growth is the same either way (32077380)
List<ExerciseChoice> _bigFirst(List<ExerciseChoice> choices) {
  int rank(ExerciseChoice choice) =>
      exerciseKind(choice.name, choice.muscleGroup).index;
  return [
    for (final kind in ExerciseKind.values)
      ...choices.where((choice) => rank(choice) == kind.index),
  ];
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

  WorkoutExercise pick(ExerciseChoice choice) {
    final kind = exerciseKind(choice.name, group);
    final reps = repsForGoal(fitnessGoal, kind);
    final last = lastDone(workouts, choice.id);
    // A hold is not counted up, so it only keeps its weight
    final target = kind == ExerciseKind.hold
        ? (reps: reps, weightKg: last?.weightKg ?? 0.0)
        : nextTarget(last, sets: sets, reps: reps);
    return WorkoutExercise(
      exerciseId: choice.id,
      exerciseName: choice.name,
      muscleGroup: group,
      sets: sets,
      reps: target.reps,
      weightKg: target.weightKg,
    );
  }

  final picked = rotateExercises(workouts, choices.toList());
  return [for (final choice in _bigFirst(picked)) pick(choice)];
}
