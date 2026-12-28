/// The most the weight_kg column can hold: numeric(6, 2) in schema.sql.
const double maxWeightKg = 9999.99;

/// Writes a number without a useless .0, such as 30 or 32.5.
String formatNumber(double number) {
  if (number == number.roundToDouble()) return number.toStringAsFixed(0);
  return number.toString();
}

/// One exercise inside a workout: a row of the workout_exercises table.
class WorkoutExercise {
  const WorkoutExercise({
    this.id,
    this.userId,
    this.workoutId,
    this.exerciseId,
    required this.exerciseName,
    required this.muscleGroup,
    required this.sets,
    required this.reps,
    required this.weightKg,
  });

  // The database creates these, so they are null before saving.
  final String? id;
  final String? userId;
  final String? workoutId;

  // Null when the exercise was deleted from the library.
  final String? exerciseId;

  // Saved here too, so old workouts stay readable after that deletion.
  final String exerciseName;
  final String muscleGroup;

  final int sets;
  final int reps;
  final double weightKg;

  /// The weight without a useless .0, such as 30 or 32.5.
  String get weightText => formatNumber(weightKg);

  factory WorkoutExercise.fromMap(Map<String, dynamic> map) {
    return WorkoutExercise(
      id: map['id'] as String?,
      userId: map['user_id'] as String?,
      workoutId: map['workout_id'] as String?,
      exerciseId: map['exercise_id'] as String?,
      exerciseName: map['exercise_name'] as String,
      muscleGroup: map['muscle_group'] as String,
      sets: map['sets'] as int,
      reps: map['reps'] as int,
      // Supabase can send 30 or 32.5, so read a num and convert it.
      weightKg: (map['weight_kg'] as num).toDouble(),
    );
  }

  /// The values to save. The database fills in id and user_id, and the
  /// Notifier adds workout_id once the workout has been saved.
  Map<String, dynamic> toMap() {
    return {
      'exercise_id': exerciseId,
      'exercise_name': exerciseName,
      'muscle_group': muscleGroup,
      'sets': sets,
      'reps': reps,
      'weight_kg': weightKg,
    };
  }
}
