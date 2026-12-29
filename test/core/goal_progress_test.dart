import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/goal_progress.dart';
import 'package:replog/models/activity.dart';
import 'package:replog/models/goal.dart';
import 'package:replog/models/water_log.dart';
import 'package:replog/models/weight_log.dart';
import 'package:replog/models/workout.dart';

void main() {
  // A Monday. Its week runs from Saturday 26 Dec to Friday 1 Jan.
  final now = DateTime(2026, 12, 28, 20);

  Workout workout(int day, int minutes) => Workout(
    title: 'Leg day',
    workoutDate: DateTime(2026, 12, day),
    durationMin: minutes,
  );
  Activity walk(int day, int minutes) => Activity(
    type: ActivityType.walk,
    durationMin: minutes,
    activityDate: DateTime(2026, 12, day),
  );
  WaterLog water(int day, int ml) =>
      WaterLog(amountMl: ml, logDate: DateTime(2026, 12, day));
  WeightLog weight(int day, double kg) =>
      WeightLog(weightKg: kg, logDate: DateTime(2026, 12, day));

  GoalProgress progress(
    GoalType type,
    double target, {
    List<WeightLog> weights = const [],
  }) {
    return progressOf(
      Goal(type: type, target: target),
      workouts: [workout(28, 45), workout(26, 50), workout(25, 60)],
      activities: [walk(28, 42), walk(25, 30)],
      water: [water(28, 750), water(28, 500), water(27, 2000)],
      weights: weights,
      now: now,
    );
  }

  test('counts the workouts since Saturday', () {
    final result = progress(GoalType.weeklyWorkouts, 4);
    expect(result.text, '2 of 4 workouts');
    expect(result.share, 0.5);
  });

  test('adds workout and activity minutes of this week', () {
    final result = progress(GoalType.weeklyActiveMinutes, 200);
    expect(result.text, '137 of 200 min');
    expect(result.share, closeTo(0.685, 0.001));
  });

  test('adds only the water of today', () {
    final result = progress(GoalType.dailyWater, 2000);
    expect(result.text, '1,250 of 2,000 ml');
    expect(result.share, 0.625);
  });

  test('a passed goal fills the bar and no more', () {
    final result = progress(GoalType.weeklyWorkouts, 1);
    expect(result.text, '2 of 1 workouts');
    expect(result.share, 1);
  });

  test('measures weight from the first entry, down or up', () {
    final losing = progress(
      GoalType.targetWeight,
      60,
      weights: [weight(26, 62), weight(1, 64)],
    );
    expect(losing.share, 0.5);
    expect(losing.text, '2 kg to go to 60 kg');

    final gaining = progress(
      GoalType.targetWeight,
      70,
      weights: [weight(26, 65), weight(1, 60)],
    );
    expect(gaining.share, 0.5);
  });

  test('asks for a weight when there is none', () {
    final result = progress(GoalType.targetWeight, 60);
    expect(result.share, 0);
    expect(result.text, 'Log a weight to start');
  });

  test('puts commas in long numbers', () {
    expect(formatNumber(0), '0');
    expect(formatNumber(999), '999');
    expect(formatNumber(1250), '1,250');
    expect(formatNumber(1234567), '1,234,567');
  });
}
