import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/goal_progress.dart';
import '../core/list_state.dart';
import '../models/goal.dart';
import 'activities_notifier.dart';
import 'auth_notifier.dart';
import 'water_notifier.dart';
import 'weight_notifier.dart';
import 'workouts_notifier.dart';

final goalsProvider = NotifierProvider<GoalsNotifier, ListState<Goal>>(
  GoalsNotifier.new,
);

/// Every goal with how far the user has come. It watches the other members'
/// data, so a new workout, activity, drink or weight moves the right bar.
final goalProgressProvider = Provider<List<GoalProgress>>((ref) {
  final workouts = ref.watch(workoutsProvider).items;
  final activities = ref.watch(activitiesProvider).items;
  final water = ref.watch(waterLogsProvider).items;
  final weights = ref.watch(weightLogsProvider).items;

  return [
    for (final goal in ref.watch(goalsProvider).items)
      progressOf(
        goal,
        workouts: workouts,
        activities: activities,
        water: water,
        weights: weights,
      ),
  ];
});

/// Holds the user's goals and does every Supabase operation on them.
/// addItem, editItem and deleteItem return true when they succeed. When they
/// fail, the message for the user is in state.error.
class GoalsNotifier extends Notifier<ListState<Goal>> {
  String? _userId;

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  ListState<Goal> build() {
    // build() runs again when the user changes, so the old list is dropped.
    _userId = ref.watch(currentUserIdProvider);

    if (_userId == null) {
      return const ListState(); // logged out
    }

    // Start loading right after build() has returned the first state.
    Future.microtask(load);
    return const ListState(isLoading: true);
  }

  /// Loads the goals in the order of GoalType. A goal has no date, so there
  /// is no newest one.
  Future<void> load() async {
    final userId = _userId;
    if (!ref.mounted || userId == null) return;

    state = ListState(items: state.items, isLoading: true);

    try {
      final rows = await supabase.from('goals').select().eq('user_id', userId);

      final List<Goal> goals = [];
      for (final row in rows) {
        goals.add(Goal.fromMap(row));
      }
      goals.sort((a, b) => a.type.index.compareTo(b.type.index));

      // Ignore the answer if another user logged in while we waited.
      if (!_isCurrentUser(userId)) return;
      state = ListState(items: goals);
    } catch (error) {
      debugPrint('Loading goals failed: $error');
      _showError(userId, 'Could not load goals. Please try again.');
    }
  }

  Future<bool> addItem(Goal goal) async {
    if (!_isValid(goal)) return false;

    // The database refuses a second goal of one type too.
    if (state.items.any((item) => item.type == goal.type)) {
      _showError(_userId, 'You already have this goal. Edit it instead.');
      return false;
    }

    return _save('Could not save the goal. Please try again.', () async {
      await supabase.from('goals').insert(goal.toMap());
    });
  }

  Future<bool> editItem(Goal goal) async {
    if (!_isValid(goal)) return false;

    return _save('Could not save your changes. Please try again.', () async {
      // single() fails if no row was updated
      await supabase
          .from('goals')
          .update(goal.toMap())
          .eq('id', goal.id!)
          .select('id')
          .single();
    });
  }

  Future<bool> deleteItem(String id) {
    return _save('Could not delete the goal. Please try again.', () async {
      await supabase.from('goals').delete().eq('id', id);
    });
  }

  /// Does one [change], then loads the list again so every screen is up to
  /// date. Keeps the list and shows [message] when the change fails.
  Future<bool> _save(String message, Future<void> Function() change) async {
    final userId = _userId;
    if (userId == null) return false;

    try {
      await change();
    } catch (error) {
      debugPrint('Changing goals failed: $error');
      _showError(userId, message);
      return false;
    }

    await load();
    return true;
  }

  /// Checks the goal before anything is sent.
  bool _isValid(Goal goal) {
    final problem = checkTarget(goal.type, goal.target);
    if (problem == null) return true;

    _showError(_userId, problem);
    return false;
  }

  bool _isCurrentUser(String? userId) => ref.mounted && userId == _userId;

  /// Keeps the list and adds a message, unless the user has changed.
  void _showError(String? userId, String message) {
    if (!_isCurrentUser(userId)) return;
    state = ListState(items: state.items, error: message);
  }
}

/// Returns the problem with a target, or null when it is valid.
String? checkTarget(GoalType type, double? target) {
  if (target == null) return 'Enter a number.';
  // The same limits as a weight entry, or the goal could never be reached
  if (type == GoalType.targetWeight) return checkWeight(target);
  if (target <= 0) return 'The target must be above 0.';
  if (target != target.roundToDouble()) return 'Enter a whole number.';
  if (target > 20000) return 'This target is too high.';
  return null;
}
