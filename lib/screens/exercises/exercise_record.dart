import '../../models/workout.dart';

/// What the user has done with one exercise so far.
/// [lastDate] is null when the user never did it.
typedef ExerciseRecord = ({int timesDone, double bestKg, DateTime? lastDate});

/// Looks through [workouts] for the exercise with this [exerciseId].
ExerciseRecord findRecord(List<Workout> workouts, String exerciseId) {
  var timesDone = 0;
  double bestKg = 0;
  DateTime? lastDate;

  for (final workout in workouts) {
    var isInWorkout = false;

    for (final exercise in workout.exercises) {
      if (exercise.exerciseId != exerciseId) continue;
      isInWorkout = true;
      if (exercise.weightKg > bestKg) bestKg = exercise.weightKg;
    }

    // An exercise that is twice in one workout still counts as one time.
    if (!isInWorkout) continue;
    timesDone++;
    if (lastDate == null || workout.workoutDate.isAfter(lastDate)) {
      lastDate = workout.workoutDate;
    }
  }
  return (timesDone: timesDone, bestKg: bestKg, lastDate: lastDate);
}
