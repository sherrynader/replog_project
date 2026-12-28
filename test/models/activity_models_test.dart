import 'package:flutter_test/flutter_test.dart';
import 'package:replog/models/activity.dart';
import 'package:replog/models/goal.dart';
import 'package:replog/models/water_log.dart';

void main() {
  test('Activity reads a row and gives back the values to save', () {
    final activity = Activity.fromMap({
      'id': 'a1',
      'user_id': 'u1',
      'type': 'walk',
      'duration_min': 42,
      'distance_km': 3,
      'activity_date': '2026-12-27',
    });

    expect(activity.type, ActivityType.walk);
    expect(activity.distanceKm, 3.0);
    expect(activity.activityDate, DateTime(2026, 12, 27));
    expect(activity.toMap(), {
      'type': 'walk',
      'duration_min': 42,
      'distance_km': 3.0,
      'activity_date': '2026-12-27',
    });
  });

  test('Activity accepts a row without a distance', () {
    final activity = Activity.fromMap({
      'type': 'swim',
      'duration_min': 20,
      'distance_km': null,
      'activity_date': '2026-12-27',
    });
    expect(activity.distanceKm, null);
    expect(activity.toMap()['distance_km'], null);
  });

  test('WaterLog reads a row and gives back the values to save', () {
    final log = WaterLog.fromMap({
      'id': 'w1',
      'amount_ml': 250,
      'log_date': '2026-12-27',
    });
    expect(log.id, 'w1');
    expect(log.toMap(), {'amount_ml': 250, 'log_date': '2026-12-27'});
  });

  test('Goal uses the names of the database for every type', () {
    const names = [
      'weekly_workouts',
      'weekly_active_minutes',
      'daily_water_ml',
      'target_weight_kg',
    ];
    for (final (index, name) in names.indexed) {
      final goal = Goal.fromMap({'id': 'g1', 'type': name, 'target': 5});
      expect(goal.type, GoalType.values[index]);
      expect(goal.toMap(), {'type': name, 'target': 5.0});
    }
  });
}
