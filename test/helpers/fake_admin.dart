import 'package:flutter/foundation.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/admin_stats.dart';
import 'package:replog/models/admin_user.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/notifiers/admin_dashboard_notifier.dart';
import 'package:replog/notifiers/admin_exercises_notifier.dart';
import 'package:replog/notifiers/admin_users_notifier.dart';

/// Keep the admin data in memory, so the screens can be tested alone.
class FakeAdminUsers extends AdminUsersNotifier {
  FakeAdminUsers(this.first);
  final ListState<AdminUser> first;
  int loads = 0;

  @override
  ListState<AdminUser> build() => first;

  @override
  Future<void> load() async => loads++;
}

class FakeAdminDashboard extends AdminDashboardNotifier {
  FakeAdminDashboard(this.first);
  final ListState<AdminStats> first;
  int loads = 0;

  @override
  ListState<AdminStats> build() => first;

  @override
  Future<void> load() async => loads++;
}

class FakeAdminExercises extends AdminExercisesNotifier {
  FakeAdminExercises(this.exercises);
  final List<Exercise> exercises;

  final List<Exercise> saved = [];
  final List<(String, bool)> archived = [];

  /// The message to answer with, or null to succeed.
  String? error;

  @override
  ListState<Exercise> build() => ListState(items: exercises);

  @override
  Future<void> load() async {}

  @override
  Future<String?> save(Exercise exercise, {Uint8List? photo}) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (error == null) saved.add(exercise);
    return error;
  }

  @override
  Future<int?> countWorkouts(String id) async => 12;

  @override
  Future<String?> setArchived(String id, bool isArchived) async {
    archived.add((id, isArchived));
    return error;
  }
}
