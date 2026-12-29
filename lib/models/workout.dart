import '../core/app_dates.dart';
import 'workout_exercise.dart';

/// One workout: a row of the workouts table, together with its exercises.
class Workout {
  const Workout({
    this.id,
    this.userId,
    required this.title,
    required this.workoutDate,
    required this.durationMin,
    this.notes,
    this.exercises = const [],
  });

  // The database creates these, so they are null before saving.
  final String? id;
  final String? userId;

  final String title;
  final DateTime workoutDate;

  /// 0 for a workout that was saved for later and not done yet.
  final int durationMin;
  final String? notes;
  final List<WorkoutExercise> exercises;

  /// True until the workout has been done.
  bool get isPlanned => durationMin == 0;

  factory Workout.fromMap(Map<String, dynamic> map) {
    // The related rows arrive as a list when both tables are selected.
    final exerciseRows = map['workout_exercises'] as List? ?? [];
    final List<WorkoutExercise> exercises = [];

    for (final row in exerciseRows) {
      exercises.add(WorkoutExercise.fromMap(row as Map<String, dynamic>));
    }

    return Workout(
      id: map['id'] as String?,
      userId: map['user_id'] as String?,
      title: map['title'] as String,
      workoutDate: DateTime.parse(map['workout_date'] as String),
      durationMin: map['duration_min'] as int? ?? 0,
      notes: map['notes'] as String?,
      exercises: exercises,
    );
  }

  /// The values to save in the workouts table. The database fills in id and
  /// user_id. Exercises are left out because they have their own table.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'workout_date': toDatabaseDate(workoutDate),
      'duration_min': durationMin,
      'notes': notes,
    };
  }
}
