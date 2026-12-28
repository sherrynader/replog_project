import '../../models/workout_exercise.dart';

/// One exercise while the user is still filling in the workout form.
/// Each entry keeps its own numbers, and the wheels change them.
class ExerciseEntry {
  ExerciseEntry({
    required this.exerciseId,
    required this.exerciseName,
    required this.muscleGroup,
    required this.sets,
    required this.reps,
    required this.weightKg,
    this.isNew = false,
  });

  /// Used when editing a workout or opening a suggested one.
  factory ExerciseEntry.fromExercise(WorkoutExercise exercise) {
    return ExerciseEntry(
      exerciseId: exercise.exerciseId,
      exerciseName: exercise.exerciseName,
      muscleGroup: exercise.muscleGroup,
      sets: exercise.sets,
      reps: exercise.reps,
      weightKg: exercise.weightKg,
    );
  }

  final String? exerciseId;
  final String exerciseName;
  final String muscleGroup;

  /// True when it was just picked, so its demonstration starts open.
  final bool isNew;

  int sets;
  int reps;
  double weightKg;

  WorkoutExercise toExercise() {
    return WorkoutExercise(
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      muscleGroup: muscleGroup,
      sets: sets,
      reps: reps,
      weightKg: weightKg,
    );
  }
}
