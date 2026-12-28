import '../models/workout.dart';
import '../models/workout_exercise.dart';

/// The rules behind the suggested workout.

/// The order also decides ties: the first one wins.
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
/// Pass the fewest sets of any muscle: at the target, all of them reached it.
String suggestionReason(String muscle, int sets, {required bool isNewUser}) {
  if (isNewUser) return 'Start with $muscle';
  if (sets >= weeklySetTarget) {
    final name = muscle[0].toUpperCase() + muscle.substring(1);
    return 'All muscles hit $weeklySetTarget sets. $name has the fewest';
  }
  // We say "leg sets" and "arm sets", not "legs sets"
  final word = dayTitle(muscle).replaceAll(' day', '').toLowerCase();
  if (sets == 0) return 'No $word sets in the last 7 days';
  return 'Only $sets $word ${sets == 1 ? 'set' : 'sets'} in the last 7 days';
}

/// An exercise from the library that can be suggested.
typedef ExerciseChoice = ({String id, String name, String muscleGroup});

/// The sets done for each muscle group today and in the 6 days before.
Map<String, int> recentSets(List<Workout> workouts, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final firstDay = DateTime(today.year, today.month, today.day - 6);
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

/// The muscle group with the fewest recent sets.
String leastTrainedMuscle(List<Workout> workouts, {DateTime? now}) {
  final sets = recentSets(workouts, now: now);
  var least = muscleGroups.first;
  for (final muscle in muscleGroups) {
    if (sets[muscle]! < sets[least]!) least = muscle;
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

/// Up to 4 exercises for the least-trained muscle group, ready to open in the
/// workout form. Empty when the library has none for that group.
List<WorkoutExercise> suggestWorkout({
  required List<Workout> workouts,
  required List<ExerciseChoice> library,
  String? fitnessGoal,
  String? level,
  DateTime? now,
}) {
  final muscle = leastTrainedMuscle(workouts, now: now);
  final choices = library.where((choice) => choice.muscleGroup == muscle);
  final sets = setsForLevel(level);
  final reps = repsForGoal(fitnessGoal);

  return [
    for (final choice in choices.take(4))
      WorkoutExercise(
        exerciseId: choice.id,
        exerciseName: choice.name,
        muscleGroup: muscle,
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
