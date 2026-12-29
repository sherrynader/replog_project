import '../models/weight_log.dart';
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

/// The average weight of the entries in the 7 days ending on [day], or null
/// when there are none. It smooths out the daily ups and downs.
double? sevenDayAverage(List<WeightLog> logs, DateTime day) {
  final first = DateTime(day.year, day.month, day.day - 6);
  final end = DateTime(day.year, day.month, day.day + 1);
  var total = 0.0;
  var count = 0;

  for (final log in logs) {
    if (log.logDate.isBefore(first) || !log.logDate.isBefore(end)) continue;
    total += log.weightKg;
    count++;
  }
  // One decimal, like a bathroom scale
  return count == 0 ? null : double.parse((total / count).toStringAsFixed(1));
}

/// How far the weight has come from [start] towards [target], from 0 to 1.
/// Works for losing and for gaining.
double targetShare(double start, double now, double target) {
  if (start == target) return now == target ? 1 : 0;
  return ((now - start) / (target - start)).clamp(0.0, 1.0);
}

/// What is left until the target weight, in words.
String targetMessage(double start, double now, double target) {
  final isReached = start > target
      ? now <= target
      : start < target
      ? now >= target
      : now == target;
  if (isReached) return 'Target of ${formatKg(target)} kg reached';

  final left = double.parse((now - target).abs().toStringAsFixed(1));
  return '${formatKg(left)} kg to go to ${formatKg(target)} kg';
}

/// Days without any activity after which the user is welcomed back.
const int breakDays = 14;

/// True when the latest workout or activity was [breakDays] or more ago.
/// A new user has nothing to come back to.
bool isReturning(
  List<Workout> workouts,
  List<DatedMinutes> activities, {
  DateTime? now,
}) {
  final dates = [
    for (final workout in workouts) workout.workoutDate,
    for (final activity in activities) activity.date,
  ];
  if (dates.isEmpty) return false;

  final latest = dates.reduce((a, b) => a.isAfter(b) ? a : b);
  final today = now ?? DateTime.now();
  // Counted in UTC, so a clock change cannot lose a day
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(latest.year, latest.month, latest.day)).inDays;
  return days >= breakDays;
}

/// This week in one plain sentence. [weeks] ends with the current week.
/// It compares with last week only when this week is ahead.
String weekSummary(List<WeekStats> weeks, int? goal) {
  final week = weeks.last;
  if (week.workoutCount == 0 && week.minutes == 0) {
    return 'A new week. One session gets it started.';
  }

  final count = week.workoutCount;
  final workouts = goal != null
      ? '$count of $goal workouts'
      : '$count ${count == 1 ? 'workout' : 'workouts'}';
  final minutes =
      '${week.minutes} active ${week.minutes == 1 ? 'minute' : 'minutes'}';
  final summary = '$workouts and $minutes this week.';

  if (weeks.length < 2) return summary;
  final more = week.minutes - weeks[weeks.length - 2].minutes;
  if (more <= 0) return summary;
  final word = more == 1 ? 'minute' : 'minutes';
  return '$summary $more more $word than last week.';
}

/// What is left of the weekly workout [goal].
String goalMessage(int count, int goal) {
  if (count >= goal) return 'Goal reached this week';
  return '${goal - count} to go this week';
}

/// A weight without a useless .0, such as 63 or 62.5.
String formatKg(double kg) {
  return kg == kg.roundToDouble() ? kg.toStringAsFixed(0) : kg.toString();
}
