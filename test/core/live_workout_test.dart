import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/live_workout.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/models/workout_exercise.dart';

WorkoutExercise exercise(String name, {int sets = 3}) => WorkoutExercise(
  exerciseId: name,
  exerciseName: name,
  muscleGroup: 'legs',
  sets: sets,
  reps: 10,
  weightKg: 30,
);

Workout plan({int minutes = 0, String? notes}) => Workout(
  id: 'w1',
  title: 'Leg day',
  workoutDate: DateTime(2026),
  durationMin: minutes,
  notes: notes,
);

void main() {
  test('the timer adds hours only when needed', () {
    expect(formatTimer(Duration.zero), '00:00');
    expect(formatTimer(const Duration(minutes: 4, seconds: 9)), '04:09');
    expect(
      formatTimer(const Duration(hours: 1, minutes: 4, seconds: 9)),
      '1:04:09',
    );
  });

  test('tapping the last set again takes its mark away', () {
    final live = LiveExercise(exercise('Squat'));
    live.tapSet(2);
    expect(live.doneSets, 2);
    live.tapSet(2);
    expect(live.doneSets, 1);
    live.tapSet(3);
    expect(live.isFinished, true);
  });

  test('saves what was done, and names what was skipped', () {
    final squat = LiveExercise(exercise('Squat'))
      ..doneSets = 2
      ..reps = 8
      ..weightKg = 32.5;
    final lunge = LiveExercise(exercise('Lunge'))
      ..doneSets = 1
      ..isSkipped = true;
    final plank = LiveExercise(exercise('Plank'));

    final done = finishedWorkout(plan(notes: 'Go slow'), [
      squat,
      lunge,
      plank,
    ], const Duration(minutes: 41, seconds: 40));

    expect(done.id, 'w1'); // the plan itself becomes a done workout
    expect(done.isPlanned, false);
    expect(done.durationMin, 42);
    expect(done.notes, 'Go slow\nSkipped: Lunge, Plank');
    expect(done.exercises.single.exerciseName, 'Squat');
    expect(done.exercises.single.sets, 2);
    expect(done.exercises.single.reps, 8);
    expect(done.exercises.single.weightKg, 32.5);
  });

  test('doing an old workout again adds a new one', () {
    final done = finishedWorkout(plan(minutes: 30, notes: 'Skipped: Lunge'), [
      LiveExercise(exercise('Squat'))..doneSets = 3,
    ], const Duration(seconds: 5));

    expect(done.id, null);
    expect(done.notes, null); // the old skipped line is gone
    expect(done.durationMin, 1); // 0 would mean "not done yet"
  });
}
