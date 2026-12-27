import 'package:flutter/material.dart';

import '../../models/workout_exercise.dart';

/// One exercise while the user is still typing in the workout form.
/// It keeps the text of the three number fields.
class ExerciseEntry {
  ExerciseEntry({
    required this.exerciseId,
    required this.exerciseName,
    required this.muscleGroup,
    required String sets,
    required String reps,
    required String weight,
  }) : setsController = TextEditingController(text: sets),
       repsController = TextEditingController(text: reps),
       weightController = TextEditingController(text: weight);

  /// Used when editing a workout or opening a suggested one.
  factory ExerciseEntry.fromExercise(WorkoutExercise exercise) {
    return ExerciseEntry(
      exerciseId: exercise.exerciseId,
      exerciseName: exercise.exerciseName,
      muscleGroup: exercise.muscleGroup,
      sets: '${exercise.sets}',
      reps: '${exercise.reps}',
      weight: exercise.weightText,
    );
  }

  final String? exerciseId;
  final String exerciseName;
  final String muscleGroup;
  final TextEditingController setsController;
  final TextEditingController repsController;
  final TextEditingController weightController;

  /// Call this only after the form has been validated.
  WorkoutExercise toExercise() {
    return WorkoutExercise(
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      muscleGroup: muscleGroup,
      sets: int.parse(setsController.text),
      reps: int.parse(repsController.text),
      weightKg: double.parse(weightController.text),
    );
  }

  void dispose() {
    setsController.dispose();
    repsController.dispose();
    weightController.dispose();
  }
}
