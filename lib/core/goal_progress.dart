import '../models/activity.dart';
import '../models/goal.dart';
import '../models/water_log.dart';
import '../models/weight_log.dart';
import '../models/workout.dart';
import 'progress_stats.dart';

/// How far the user has come with one goal.
class GoalProgress {
  const GoalProgress({
    required this.goal,
    required this.share,
    required this.text,
  });

  final Goal goal;

  /// How full the bar is, from 0 to 1.
  final double share;

  /// The progress in words, such as 2 of 4.
  final String text;
}

/// Works out the progress of [goal] from the other modules' data. The totals
/// come from progress_stats.dart, so Home and Goals show the same numbers.
/// Tests pass [now] to use a fixed day.
GoalProgress progressOf(
  Goal goal, {
  required List<Workout> workouts,
  required List<Activity> activities,
  required List<WaterLog> water,
  required List<WeightLog> weights,
  DateTime? now,
}) {
  if (goal.type == GoalType.targetWeight) return _weightProgress(goal, weights);

  final int done;
  if (goal.type == GoalType.dailyWater) {
    done = waterToday([
      for (final log in water) (date: log.logDate, ml: log.amountMl),
    ], now: now);
  } else {
    // weeks: 1 gives one item, the current Saturday to Friday week
    final week = weeklyStats(
      workouts,
      [
        for (final activity in activities)
          (date: activity.activityDate, minutes: activity.durationMin),
      ],
      weeks: 1,
      now: now,
    ).single;
    done = goal.type == GoalType.weeklyWorkouts
        ? week.workoutCount
        : week.minutes;
  }

  return GoalProgress(
    goal: goal,
    share: (done / goal.target).clamp(0.0, 1.0),
    text:
        '${formatNumber(done)} of ${formatNumber(goal.target.round())} '
        '${goal.type.unit}',
  );
}

/// A weight goal can go down or up, so it is measured from the first weight
/// the user logged. [weights] is sorted newest first.
GoalProgress _weightProgress(Goal goal, List<WeightLog> weights) {
  if (weights.isEmpty) {
    return GoalProgress(goal: goal, share: 0, text: 'Log a weight to start');
  }
  final start = weights.last.weightKg;
  final current = weights.first.weightKg;

  return GoalProgress(
    goal: goal,
    share: targetShare(start, current, goal.target),
    text: targetMessage(start, current, goal.target),
  );
}

/// Puts a comma before every three digits, such as 1,250.
String formatNumber(int number) {
  final digits = '$number';
  var result = '';
  for (var i = 0; i < digits.length; i++) {
    final digitsLeft = digits.length - i;
    if (i > 0 && digitsLeft % 3 == 0) result += ',';
    result += digits[i];
  }
  return result;
}
