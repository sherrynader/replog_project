import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/activity.dart';
import 'package:replog/models/goal.dart';
import 'package:replog/models/water_log.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/notifiers/activities_notifier.dart';
import 'package:replog/notifiers/goals_notifier.dart';
import 'package:replog/notifiers/water_notifier.dart';
import 'package:replog/notifiers/workouts_notifier.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/activity_app.dart';
import '../helpers/fake_activity_server.dart';
import '../helpers/fake_workouts_notifier.dart';

void main() {
  late FakeActivityServer server;
  late SupabaseClient client;
  late ProviderContainer container;

  final today = DateTime.now();

  setUp(() async {
    server = FakeActivityServer();
    await server.start();
    client = SupabaseClient(server.url, 'test-key');
  });

  tearDown(() async {
    await client.dispose();
    await server.stop();
  });

  bool isLoading() =>
      container.read(activitiesProvider).isLoading ||
      container.read(waterLogsProvider).isLoading ||
      container.read(goalsProvider).isLoading;

  Future<void> waitForLoad() async {
    while (isLoading()) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  /// Logs in as u1 and waits until everything has loaded.
  Future<void> open() async {
    container = ProviderContainer.test(
      overrides: serverOverrides(
        client,
        FakeWorkoutsNotifier(const ListState()),
      ),
    );
    container.listen(activitiesProvider, (previous, next) {});
    container.listen(goalProgressProvider, (previous, next) {});
    await waitForLoad();
  }

  Activity walk({String? id, int minutes = 30, double? km, DateTime? date}) {
    return Activity(
      id: id,
      type: ActivityType.walk,
      durationMin: minutes,
      distanceKm: km,
      activityDate: date ?? DateTime(2026, 12, 20),
    );
  }

  group('checks', () {
    test('duration', () {
      expect(checkDuration(1), null);
      expect(checkDuration(1440), null);
      expect(checkDuration(0), isNotNull);
      expect(checkDuration(1441), isNotNull);
      expect(checkDuration(null), isNotNull);
    });

    test('distance is optional but above 0', () {
      expect(checkDistance(null), null);
      expect(checkDistance(3.4), null);
      expect(checkDistance(0), isNotNull);
      expect(checkDistance(1000), isNotNull);
    });

    test('date is not in the future', () {
      final now = DateTime(2026, 12, 31, 8);
      expect(checkActivityDate(DateTime(2026, 12, 31, 23), now: now), null);
      expect(checkActivityDate(DateTime(2027, 1, 1), now: now), isNotNull);
    });

    test('target', () {
      expect(checkTarget(GoalType.weeklyWorkouts, 4), null);
      expect(checkTarget(GoalType.weeklyWorkouts, 0), isNotNull);
      expect(checkTarget(GoalType.weeklyWorkouts, 2.5), isNotNull);
      expect(checkTarget(GoalType.dailyWater, null), isNotNull);
      expect(checkTarget(GoalType.targetWeight, 58.5), null);
      expect(checkTarget(GoalType.targetWeight, 20), isNotNull);
    });
  });

  group('activities', () {
    ActivitiesNotifier notifier() =>
        container.read(activitiesProvider.notifier);
    ListState<Activity> state() => container.read(activitiesProvider);

    test('load, add, edit and delete', () async {
      server.seed('activities', walk(date: DateTime(2026, 12, 1)).toMap());
      server.seed('activities', walk(minutes: 99).toMap(), user: 'u2');
      await open();
      expect(state().items.single.durationMin, 30);

      expect(await notifier().addItem(walk(minutes: 42, km: 3.4)), isTrue);
      expect(state().items.map((item) => item.durationMin), [42, 30]);
      expect(state().items.first.distanceKm, 3.4);

      final id = state().items.first.id!;
      expect(await notifier().editItem(walk(id: id, minutes: 50)), isTrue);
      expect(state().items.first.durationMin, 50);
      expect(state().items.first.distanceKm, null);

      expect(await notifier().deleteItem(id), isTrue);
      expect(state().items.single.durationMin, 30);
    });

    test('a wrong activity is not sent', () async {
      await open();
      server.requests.clear();

      expect(await notifier().addItem(walk(minutes: 0)), isFalse);
      expect(state().error, 'The duration must be above 0.');
      final tomorrow = DateTime(today.year, today.month, today.day + 1);
      expect(await notifier().addItem(walk(date: tomorrow)), isFalse);
      expect(state().error, contains('future'));
      expect(server.requests, isEmpty);
    });

    test('a failure keeps the list and shows a message', () async {
      server.seed('activities', walk().toMap());
      await open();
      server.failures.addAll([
        'POST activities',
        'PATCH activities',
        'DELETE activities',
      ]);
      final id = state().items.single.id!;

      expect(await notifier().addItem(walk()), isFalse);
      expect(await notifier().editItem(walk(id: id)), isFalse);
      expect(await notifier().deleteItem(id), isFalse);
      expect(state().error, contains('Could not delete'));
      expect(state().items, hasLength(1));
    });

    test('a failed load can be tried again', () async {
      server.failures.add('GET activities');
      await open();
      expect(state().error, contains('Could not load activities'));

      await notifier().load();
      expect(state().error, null);
    });
  });

  group('water', () {
    WaterNotifier notifier() => container.read(waterLogsProvider.notifier);
    ListState<WaterLog> state() => container.read(waterLogsProvider);

    test('undo removes the latest drink of today', () async {
      final yesterday = DateTime(today.year, today.month, today.day - 1);
      server.seed(
        'water_logs',
        WaterLog(amountMl: 900, logDate: yesterday).toMap(),
      );
      await open();
      expect(lastDrinkToday(state().items), null);

      await notifier().addItem(WaterLog(amountMl: 250, logDate: today));
      await notifier().addItem(WaterLog(amountMl: 500, logDate: today));
      expect(state().items.map((log) => log.amountMl), [500, 250, 900]);

      await notifier().deleteItem(lastDrinkToday(state().items)!.id!);
      expect(state().items.map((log) => log.amountMl), [250, 900]);
    });

    test('a second tap while saving is ignored', () async {
      await open();
      final drink = WaterLog(amountMl: 250, logDate: today);

      final first = notifier().addItem(drink);
      expect(await notifier().addItem(drink), isFalse);
      expect(await first, isTrue);
      expect(state().items, hasLength(1));
    });

    test('a failure keeps the water and turns the buttons on', () async {
      await open();
      server.failures.add('POST water_logs');

      final drink = WaterLog(amountMl: 250, logDate: today);
      expect(await notifier().addItem(drink), isFalse);
      expect(state().error, 'Could not add the water.');
      expect(state().isLoading, isFalse);
    });
  });

  group('goals', () {
    GoalsNotifier notifier() => container.read(goalsProvider.notifier);
    ListState<Goal> state() => container.read(goalsProvider);
    const water = Goal(type: GoalType.dailyWater, target: 2000);
    const workouts = Goal(type: GoalType.weeklyWorkouts, target: 4);

    test('load, add, edit and delete in a fixed order', () async {
      server.seed('goals', water.toMap());
      await open();
      await notifier().addItem(workouts);
      expect(state().items.map((goal) => goal.type), [
        GoalType.weeklyWorkouts,
        GoalType.dailyWater,
      ]);

      final id = state().items.first.id!;
      await notifier().editItem(
        Goal(id: id, type: GoalType.weeklyWorkouts, target: 5),
      );
      expect(state().items.first.target, 5);

      await notifier().deleteItem(id);
      expect(state().items.single.type, GoalType.dailyWater);
    });

    test('a second goal of one type is refused', () async {
      server.seed('goals', water.toMap());
      await open();

      expect(await notifier().addItem(water), isFalse);
      expect(state().error, contains('already have this goal'));
      expect(server.requests, isNot(contains('POST goals')));
    });

    test('water, an activity and a workout move their bars', () async {
      server.seed('goals', workouts.toMap());
      server.seed('goals', water.toMap());
      server.seed(
        'goals',
        const Goal(type: GoalType.weeklyActiveMinutes, target: 100).toMap(),
      );
      await open();
      List<String> texts() => [
        for (final item in container.read(goalProgressProvider)) item.text,
      ];
      expect(texts(), ['0 of 4 workouts', '0 of 100 min', '0 of 2,000 ml']);

      await container
          .read(waterLogsProvider.notifier)
          .addItem(WaterLog(amountMl: 500, logDate: today));
      expect(texts(), ['0 of 4 workouts', '0 of 100 min', '500 of 2,000 ml']);

      await container
          .read(activitiesProvider.notifier)
          .addItem(walk(minutes: 40, date: today));
      expect(texts(), ['0 of 4 workouts', '40 of 100 min', '500 of 2,000 ml']);

      await container
          .read(workoutsProvider.notifier)
          .addItem(
            Workout(title: 'Leg day', workoutDate: today, durationMin: 45),
          );
      expect(texts(), ['1 of 4 workouts', '85 of 100 min', '500 of 2,000 ml']);
    });
  });

  test('logging out empties every list, and the next user loads', () async {
    server.seed('activities', walk().toMap());
    server.seed('water_logs', {'amount_ml': 250, 'log_date': '2026-12-20'});
    server.seed('goals', {'type': 'daily_water_ml', 'target': 2000});
    server.seed('activities', walk(minutes: 77).toMap(), user: 'u2');
    await open();
    expect(container.read(goalProgressProvider), hasLength(1));

    container.read(testUserProvider.notifier).change(null);
    expect(container.read(activitiesProvider).items, isEmpty);
    expect(container.read(waterLogsProvider).items, isEmpty);
    expect(container.read(goalsProvider).items, isEmpty);

    container.read(testUserProvider.notifier).change('u2');
    await waitForLoad();
    expect(container.read(activitiesProvider).items.single.durationMin, 77);
    expect(container.read(goalsProvider).items, isEmpty);
  });
}
