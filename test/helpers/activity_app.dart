import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:replog/notifiers/activities_notifier.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/goals_notifier.dart';
import 'package:replog/notifiers/water_notifier.dart';
import 'package:replog/notifiers/workouts_notifier.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TestUserNotifier extends Notifier<String?> {
  @override
  String? build() => 'u1';

  void change(String? userId) => state = userId;
}

/// The signed-in user of a test, so that it can log in and out.
final testUserProvider = NotifierProvider<TestUserNotifier, String?>(
  TestUserNotifier.new,
);

class TestActivitiesNotifier extends ActivitiesNotifier {
  TestActivitiesNotifier(this.client);

  final SupabaseClient client;

  @override
  SupabaseClient get supabase => client;
}

class TestWaterNotifier extends WaterNotifier {
  TestWaterNotifier(this.client);

  final SupabaseClient client;

  @override
  SupabaseClient get supabase => client;
}

class TestGoalsNotifier extends GoalsNotifier {
  TestGoalsNotifier(this.client);

  final SupabaseClient client;

  @override
  SupabaseClient get supabase => client;
}

/// Connects the real Notifiers of Member 4 to a fake server.
List<Override> serverOverrides(
  SupabaseClient client,
  WorkoutsNotifier workouts,
) {
  return [
    currentUserIdProvider.overrideWith((ref) => ref.watch(testUserProvider)),
    activitiesProvider.overrideWith(() => TestActivitiesNotifier(client)),
    waterLogsProvider.overrideWith(() => TestWaterNotifier(client)),
    goalsProvider.overrideWith(() => TestGoalsNotifier(client)),
    workoutsProvider.overrideWith(() => workouts),
  ];
}
