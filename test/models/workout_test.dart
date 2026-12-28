import 'package:flutter_test/flutter_test.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/models/workout_exercise.dart';

void main() {
  Map<String, dynamic> exerciseRow() {
    return {
      'id': 'we1',
      'user_id': 'u1',
      'workout_id': 'w1',
      'exercise_id': 'e1',
      'exercise_name': 'Squat',
      'muscle_group': 'legs',
      'sets': 3,
      'reps': 10,
      'weight_kg': 30,
    };
  }

  Map<String, dynamic> workoutRow() {
    return {
      'id': 'w1',
      'user_id': 'u1',
      'title': 'Leg day',
      'workout_date': '2026-12-27',
      'duration_min': 45,
      'notes': 'Felt strong',
      'workout_exercises': [exerciseRow()],
    };
  }

  group('WorkoutExercise', () {
    test('fromMap reads every column', () {
      final exercise = WorkoutExercise.fromMap(exerciseRow());

      expect(exercise.id, 'we1');
      expect(exercise.userId, 'u1');
      expect(exercise.workoutId, 'w1');
      expect(exercise.exerciseId, 'e1');
      expect(exercise.exerciseName, 'Squat');
      expect(exercise.muscleGroup, 'legs');
      expect(exercise.sets, 3);
      expect(exercise.reps, 10);
      expect(exercise.weightKg, 30.0);
    });

    test('fromMap accepts a decimal weight', () {
      final row = exerciseRow();
      row['weight_kg'] = 32.5;

      expect(WorkoutExercise.fromMap(row).weightKg, 32.5);
    });

    test('weight and muscle group are formatted for the screens', () {
      final row = exerciseRow();
      expect(WorkoutExercise.fromMap(row).weightText, '30');
      expect(WorkoutExercise.fromMap(row).muscleGroupText, 'Legs');

      row['weight_kg'] = 32.5;
      expect(WorkoutExercise.fromMap(row).weightText, '32.5');
    });

    test('a deleted library exercise keeps its name and muscle group', () {
      final row = exerciseRow();
      row['exercise_id'] = null;
      final exercise = WorkoutExercise.fromMap(row);

      expect(exercise.exerciseId, null);
      expect(exercise.exerciseName, 'Squat');
      expect(exercise.muscleGroup, 'legs');
      expect(exercise.toMap()['exercise_id'], null);
    });

    test('a new exercise needs no ids, and toMap leaves them out', () {
      const exercise = WorkoutExercise(
        exerciseName: 'Lunge',
        muscleGroup: 'legs',
        sets: 3,
        reps: 12,
        weightKg: 8,
      );

      expect(exercise.id, null);
      expect(exercise.toMap(), {
        'exercise_id': null,
        'exercise_name': 'Lunge',
        'muscle_group': 'legs',
        'sets': 3,
        'reps': 12,
        'weight_kg': 8.0,
      });
    });
  });

  group('Workout', () {
    test('fromMap reads the workout and its exercises', () {
      final workout = Workout.fromMap(workoutRow());

      expect(workout.id, 'w1');
      expect(workout.userId, 'u1');
      expect(workout.title, 'Leg day');
      expect(workout.workoutDate, DateTime(2026, 12, 27));
      expect(workout.durationMin, 45);
      expect(workout.notes, 'Felt strong');
      expect(workout.exercises.length, 1);
      expect(workout.exercises.first.exerciseName, 'Squat');
    });

    test('fromMap handles missing notes, duration and exercises', () {
      final row = workoutRow();
      row['notes'] = null;
      row['duration_min'] = null;
      row.remove('workout_exercises');
      final workout = Workout.fromMap(row);

      expect(workout.notes, null);
      expect(workout.durationMin, 0);
      expect(workout.exercises, isEmpty);
    });

    test('toMap has only the columns the app writes', () {
      final workout = Workout.fromMap(workoutRow());

      expect(workout.toMap(), {
        'title': 'Leg day',
        'workout_date': '2026-12-27',
        'duration_min': 45,
        'notes': 'Felt strong',
      });
    });
  });
}
