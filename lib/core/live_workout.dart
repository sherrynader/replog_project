import '../models/workout.dart';
import '../models/workout_exercise.dart';

/// One exercise while the user is doing it. The screen changes the numbers.
class LiveExercise {
  LiveExercise(this.plan) : reps = plan.reps, weightKg = plan.weightKg;

  /// What the user planned to do.
  final WorkoutExercise plan;

  // What the user really does
  int reps;
  double weightKg;
  int doneSets = 0;
  bool isSkipped = false;

  bool get isFinished => isSkipped || doneSets == plan.sets;

  /// Tapping the last marked set again takes its mark away.
  void tapSet(int number) {
    doneSets = doneSets == number ? number - 1 : number;
  }
}

/// Writes the time on the timer, such as 04:09, or 1:04:09 after an hour.
String formatTimer(Duration time) {
  String two(int number) => number.toString().padLeft(2, '0');

  final minutes = two(time.inMinutes % 60);
  final seconds = two(time.inSeconds % 60);
  if (time.inHours == 0) return '$minutes:$seconds';
  return '${time.inHours}:$minutes:$seconds';
}

/// The names of the exercises without any marked set.
List<String> skippedNames(List<LiveExercise> exercises) {
  return [
    for (final exercise in exercises)
      if (exercise.isSkipped || exercise.doneSets == 0)
        exercise.plan.exerciseName,
  ];
}

/// The workout to save: only what was really done, with the real time.
/// The names of the skipped exercises go into the notes.
Workout finishedWorkout(
  Workout plan,
  List<LiveExercise> exercises,
  Duration time,
) {
  final skipped = skippedNames(exercises);
  final notes = [
    // Leaves out the skipped line of an older workout that is done again
    for (final line in (plan.notes ?? '').split('\n'))
      if (line.isNotEmpty && !line.startsWith('Skipped: ')) line,
    if (skipped.isNotEmpty) 'Skipped: ${skipped.join(', ')}',
  ].join('\n');

  // 0 minutes means "not done yet", so a very short workout counts as 1
  final minutes = (time.inSeconds / 60).round();

  return Workout(
    // A planned workout becomes a done one. Doing an old one again adds a new
    // workout, so the old one stays in the history.
    id: plan.isPlanned ? plan.id : null,
    title: plan.title,
    workoutDate: DateTime.now(),
    durationMin: minutes < 1 ? 1 : minutes,
    notes: notes.isEmpty ? null : notes,
    exercises: [
      for (final exercise in exercises)
        if (!exercise.isSkipped && exercise.doneSets > 0)
          WorkoutExercise(
            exerciseId: exercise.plan.exerciseId,
            exerciseName: exercise.plan.exerciseName,
            muscleGroup: exercise.plan.muscleGroup,
            sets: exercise.doneSets,
            reps: exercise.reps,
            weightKg: exercise.weightKg,
          ),
    ],
  );
}
