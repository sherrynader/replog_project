import '../models/workout.dart';
import 'app_dates.dart';

/// The numbers shown on Home and Progress. Activities and water arrive as
/// plain date and amount pairs, so these functions need only workouts.

/// The totals of one Saturday to Friday week.
class WeekStats {
  const WeekStats({
    required this.weekStart,
    required this.workoutCount,
    required this.minutes,
  });

  final DateTime weekStart;
  final int workoutCount;

  /// Workout minutes plus activity minutes.
  final int minutes;
}

typedef DatedMinutes = ({DateTime date, int minutes});
typedef DatedWater = ({DateTime date, int ml});
/// A personal record: when it was first reached, and whether it is new.
typedef BestLift = ({
  String exerciseName,
  double weightKg,
  DateTime date,
  bool isNew,
});

/// The last [weeks] weeks, oldest first, ending with the current week.
/// A week with nothing in it is still listed, with zeros.
List<WeekStats> weeklyStats(
  List<Workout> workouts,
  List<DatedMinutes> activities, {
  int weeks = 6,
  DateTime? now,
}) {
  final thisWeek = startOfWeek(now ?? DateTime.now());
  final List<WeekStats> result = [];

  for (var weeksAgo = weeks - 1; weeksAgo >= 0; weeksAgo--) {
    final weekStart = DateTime(
      thisWeek.year,
      thisWeek.month,
      thisWeek.day - 7 * weeksAgo,
    );
    var workoutCount = 0;
    var minutes = 0;

    for (final workout in workouts) {
      if (startOfWeek(workout.workoutDate) == weekStart) {
        workoutCount++;
        minutes += workout.durationMin;
      }
    }
    for (final activity in activities) {
      if (startOfWeek(activity.date) == weekStart) {
        minutes += activity.minutes;
      }
    }

    result.add(
      WeekStats(
        weekStart: weekStart,
        workoutCount: workoutCount,
        minutes: minutes,
      ),
    );
  }
  return result;
}

/// Today's workout minutes plus activity minutes.
int activeMinutesToday(
  List<Workout> workouts,
  List<DatedMinutes> activities, {
  DateTime? now,
}) {
  var minutes = 0;
  for (final workout in workouts) {
    if (isToday(workout.workoutDate, now: now)) minutes += workout.durationMin;
  }
  for (final activity in activities) {
    if (isToday(activity.date, now: now)) minutes += activity.minutes;
  }
  return minutes;
}

/// The water drunk today, in ml.
int waterToday(List<DatedWater> logs, {DateTime? now}) {
  var total = 0;
  for (final log in logs) {
    if (isToday(log.date, now: now)) total += log.ml;
  }
  return total;
}

/// The heaviest weight lifted for each exercise, heaviest first.
/// Exercises done without weight are left out. A record is new when it was
/// set in the last 7 days and beat a lighter one from an earlier day.
List<BestLift> bestLifts(List<Workout> workouts, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final firstNewDay = DateTime(today.year, today.month, today.day - 6);
  // Oldest first, so each heavier lift replaces the one before it
  final oldestFirst = [...workouts]
    ..sort((a, b) => a.workoutDate.compareTo(b.workoutDate));
  final Map<String, ({double kg, DateTime date, bool beat})> best = {};

  for (final workout in oldestFirst) {
    final date = workout.workoutDate;

    for (final exercise in workout.exercises) {
      final current = best[exercise.exerciseName];
      if (exercise.weightKg <= (current?.kg ?? 0)) continue;

      // Two sets on the same day do not beat an earlier record by themselves
      final beat =
          current != null && (current.beat || !_isSameDay(current.date, date));
      best[exercise.exerciseName] = (
        kg: exercise.weightKg,
        date: date,
        beat: beat,
      );
    }
  }

  final List<BestLift> lifts = [
    for (final entry in best.entries)
      (
        exerciseName: entry.key,
        weightKg: entry.value.kg,
        date: entry.value.date,
        isNew: entry.value.beat && !entry.value.date.isBefore(firstNewDay),
      ),
  ];
  // Equal weights: the newest record first
  lifts.sort((a, b) {
    final byWeight = b.weightKg.compareTo(a.weightKg);
    return byWeight != 0 ? byWeight : b.date.compareTo(a.date);
  });
  return lifts;
}

bool _isSameDay(DateTime a, DateTime b) => isToday(a, now: b);

/// Weeks in a row with at least one workout. The current week is still open,
/// so having no workout in it yet does not break the streak.
int weekStreak(List<Workout> workouts, {DateTime? now}) {
  final weeks = {
    for (final workout in workouts) startOfWeek(workout.workoutDate),
  };
  var week = startOfWeek(now ?? DateTime.now());
  DateTime before(DateTime start) =>
      DateTime(start.year, start.month, start.day - 7);

  if (!weeks.contains(week)) week = before(week);

  var streak = 0;
  while (weeks.contains(week)) {
    streak++;
    week = before(week);
  }
  return streak;
}

/// What is left of the weekly workout [goal].
String goalMessage(int count, int goal) {
  if (count >= goal) return 'Goal reached this week';
  return '${goal - count} more to reach your goal';
}

/// A weight without a useless .0, such as 63 or 62.5.
String formatKg(double kg) {
  return kg == kg.roundToDouble() ? kg.toStringAsFixed(0) : kg.toString();
}
