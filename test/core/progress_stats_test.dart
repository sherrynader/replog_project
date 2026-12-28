import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/progress_stats.dart';
import 'package:replog/models/weight_log.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/models/workout_exercise.dart';

Workout workout(DateTime date, {int min = 45, double kg = 30, String? name}) {
  return Workout(
    title: 'Test',
    workoutDate: date,
    durationMin: min,
    exercises: [
      WorkoutExercise(
        exerciseName: name ?? 'Squat',
        muscleGroup: 'legs',
        sets: 3,
        reps: 10,
        weightKg: kg,
      ),
    ],
  );
}

void main() {
  // A Monday. Its week runs from Saturday 26 Dec to Friday 1 Jan.
  final now = DateTime(2026, 12, 28, 10);

  test('lists six weeks, oldest first, with empty weeks as zeros', () {
    final weeks = weeklyStats([], [], now: now);

    expect(weeks.length, 6);
    expect(weeks.first.weekStart, DateTime(2026, 11, 21));
    expect(weeks.last.weekStart, DateTime(2026, 12, 26));
    expect(weeks.every((w) => w.workoutCount == 0 && w.minutes == 0), isTrue);
  });

  test('adds workouts and activities to the right week', () {
    final weeks = weeklyStats(
      [
        workout(DateTime(2026, 12, 26)), // Saturday, this week
        workout(DateTime(2026, 12, 25), min: 20), // Friday, last week
        workout(DateTime(2026, 11, 20)), // too old
      ],
      [(date: DateTime(2026, 12, 27), minutes: 30)],
      now: now,
    );

    expect(weeks.last.workoutCount, 1);
    expect(weeks.last.minutes, 75);
    expect(weeks[4].workoutCount, 1);
    expect(weeks[4].minutes, 20);
    expect(weeks.first.workoutCount, 0);
  });

  test('counts only today for active minutes and water', () {
    final yesterday = DateTime(2026, 12, 27);

    expect(
      activeMinutesToday(
        [workout(now), workout(yesterday)],
        [(date: now, minutes: 15), (date: yesterday, minutes: 90)],
        now: now,
      ),
      60,
    );
    expect(
      waterToday([
        (date: now, ml: 250),
        (date: now, ml: 500),
        (date: yesterday, ml: 1000),
      ], now: now),
      750,
    );
  });

  test('counts weeks in a row, forgiving the week still open', () {
    final lastWeek = workout(DateTime(2026, 12, 25));
    final weekBefore = workout(DateTime(2026, 12, 18));
    final thisWeek = workout(DateTime(2026, 12, 26));

    expect(weekStreak([], now: now), 0);
    expect(weekStreak([thisWeek], now: now), 1);
    expect(weekStreak([lastWeek, weekBefore], now: now), 2);
    expect(weekStreak([thisWeek, lastWeek, weekBefore], now: now), 3);
    // A missed week ends it
    expect(weekStreak([thisWeek, weekBefore], now: now), 1);
    expect(weekStreak([weekBefore], now: now), 0);
  });

  test('averages the weights of the last 7 days', () {
    WeightLog log(int day, double kg) {
      return WeightLog(weightKg: kg, logDate: DateTime(2026, 12, day));
    }

    final logs = [log(28, 62), log(24, 63), log(22, 64.2), log(21, 99)];

    expect(sevenDayAverage(logs, DateTime(2026, 12, 28)), 63.1);
    expect(sevenDayAverage(logs, DateTime(2026, 12, 1)), null);
  });

  test('measures the way to a target weight, down or up', () {
    expect(targetShare(64, 62.5, 58), 0.25);
    expect(targetShare(60, 62, 64), 0.5);
    expect(targetShare(64, 66, 58), 0); // moved away
    expect(targetShare(64, 57, 58), 1); // past it

    expect(targetMessage(64, 62.5, 58), '4.5 kg to go to 58 kg');
    expect(targetMessage(64, 57, 58), 'Target of 58 kg reached');
    expect(targetMessage(60, 64, 64), 'Target of 64 kg reached');
  });

  test('says what is left of the weekly goal', () {
    expect(goalMessage(2, 4), '2 to go this week');
    expect(goalMessage(4, 4), 'Goal reached this week');
    expect(goalMessage(5, 4), 'Goal reached this week');
  });

  test('keeps the heaviest lift per exercise, heaviest first', () {
    final lifts = bestLifts([
      workout(now, kg: 40),
      workout(now, kg: 30),
      workout(now, kg: 60, name: 'Deadlift'),
      workout(now, kg: 0, name: 'Plank'),
    ], now: now);

    expect(lifts.map((lift) => '${lift.exerciseName} ${lift.weightKg}'), [
      'Deadlift 60.0',
      'Squat 40.0',
    ]);
  });

  test('marks a record new only when it beat an earlier day recently', () {
    BestLift lift(List<Workout> workouts) {
      return bestLifts(workouts, now: now).single;
    }

    final old = workout(DateTime(2026, 12, 1), kg: 30);
    final recent = workout(DateTime(2026, 12, 27), kg: 35);

    expect(lift([recent, old]).isNew, isTrue);
    expect(lift([recent, old]).date, DateTime(2026, 12, 27));
    // The first time is not a record broken
    expect(lift([recent]).isNew, isFalse);
    // Nor is matching an old one, which keeps its first date
    final match = lift([old, workout(DateTime(2026, 12, 27), kg: 30)]);
    expect(match.isNew, isFalse);
    expect(match.date, DateTime(2026, 12, 1));
    // Broken too long ago
    expect(
      lift([old, workout(DateTime(2026, 12, 10), kg: 35)]).isNew,
      isFalse,
    );
  });

  test('welcomes back after two weeks without anything', () {
    final now = DateTime(2026, 12, 28);
    Workout on(int day) => Workout(
      title: 'Test',
      workoutDate: DateTime(2026, 12, day),
      durationMin: 30,
      exercises: const [],
    );

    expect(isReturning([], [], now: now), false);
    expect(isReturning([on(14)], [], now: now), true);
    expect(isReturning([on(15)], [], now: now), false);
    // A recent walk means there was no break
    final walk = (date: DateTime(2026, 12, 27), minutes: 20);
    expect(isReturning([on(1)], [walk], now: now), false);
  });

  test('says the week in one sentence, comparing only when ahead', () {
    WeekStats week(int count, int minutes) => WeekStats(
      weekStart: DateTime(2026, 12, 26),
      workoutCount: count,
      minutes: minutes,
    );

    expect(
      weekSummary([week(1, 40), week(2, 60)], 4),
      '2 of 4 workouts and 60 active minutes this week. '
      '20 more minutes than last week.',
    );
    expect(
      weekSummary([week(3, 90), week(1, 30)], null),
      '1 workout and 30 active minutes this week.',
    );
    expect(
      weekSummary([week(3, 90), week(0, 0)], 4),
      'A new week. One session gets it started.',
    );
  });
}
