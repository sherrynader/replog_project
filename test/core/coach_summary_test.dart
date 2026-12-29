import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/coach_summary.dart';
import 'package:replog/core/goal_progress.dart';
import 'package:replog/models/activity.dart';
import 'package:replog/models/goal.dart';
import 'package:replog/models/water_log.dart';

void main() {
  final now = DateTime(2026, 12, 29, 18);

  test('describes the water, goals and recent activities', () {
    final summary = coachSummary(
      activities: [
        Activity(
          type: ActivityType.walk,
          durationMin: 42,
          distanceKm: 3.4,
          activityDate: DateTime(2026, 12, 28),
        ),
        Activity(
          type: ActivityType.run,
          durationMin: 20,
          activityDate: DateTime(2026, 12, 1),
        ),
      ],
      water: [
        WaterLog(amountMl: 500, logDate: DateTime(2026, 12, 29)),
        WaterLog(amountMl: 250, logDate: DateTime(2026, 12, 29)),
        WaterLog(amountMl: 900, logDate: DateTime(2026, 12, 28)),
      ],
      goals: const [
        GoalProgress(
          goal: Goal(type: GoalType.dailyWater, target: 2000),
          share: 0.375,
          text: '750 of 2,000',
        ),
      ],
      now: now,
    );

    expect(summary, contains('Today is 29 Dec 2026.'));
    expect(summary, contains('Water today: 750 ml.'));
    expect(summary, contains('- Water per day (ml): 750 of 2,000'));
    expect(summary, contains('- 28 Dec 2026: Walk, 42 min, 3.4 km'));
    // Older than 14 days
    expect(summary, isNot(contains('Run')));
  });

  test('says when there is nothing yet', () {
    final summary = coachSummary(
      activities: [],
      water: [],
      goals: [],
      now: now,
    );
    expect(summary, contains('- none set'));
    expect(summary, contains('- none'));
    expect(summary, contains('Water today: 0 ml.'));
  });
}
