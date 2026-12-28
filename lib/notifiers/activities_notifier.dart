import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/list_state.dart';
import '../models/activity.dart';
import 'auth_notifier.dart';

final activitiesProvider =
    NotifierProvider<ActivitiesNotifier, ListState<Activity>>(
      ActivitiesNotifier.new,
    );

/// Holds the user's activities and does every Supabase operation on them.
/// addItem, editItem and deleteItem return true when they succeed. When they
/// fail, the message for the user is in state.error.
class ActivitiesNotifier extends Notifier<ListState<Activity>> {
  String? _userId;

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  ListState<Activity> build() {
    // build() runs again when the user changes, so the old list is dropped.
    _userId = ref.watch(currentUserIdProvider);

    if (_userId == null) {
      return const ListState(); // logged out
    }

    // Start loading right after build() has returned the first state.
    Future.microtask(load);
    return const ListState(isLoading: true);
  }

  /// Loads the activities, newest first.
  Future<void> load() async {
    final userId = _userId;
    if (!ref.mounted || userId == null) return;

    state = ListState(items: state.items, isLoading: true);

    try {
      final rows = await supabase
          .from('activities')
          .select()
          .eq('user_id', userId)
          .order('activity_date', ascending: false)
          .order('id');

      final List<Activity> activities = [];
      for (final row in rows) {
        activities.add(Activity.fromMap(row));
      }

      // Ignore the answer if another user logged in while we waited.
      if (!_isCurrentUser(userId)) return;
      state = ListState(items: activities);
    } catch (error) {
      debugPrint('Loading activities failed: $error');
      _showError(userId, 'Could not load activities. Please try again.');
    }
  }

  Future<bool> addItem(Activity activity) async {
    if (!_isValid(activity)) return false;

    return _save('Could not save the activity. Please try again.', () async {
      await supabase.from('activities').insert(activity.toMap());
    });
  }

  Future<bool> editItem(Activity activity) async {
    if (!_isValid(activity)) return false;

    return _save('Could not save your changes. Please try again.', () async {
      // single() fails if no row was updated
      await supabase
          .from('activities')
          .update(activity.toMap())
          .eq('id', activity.id!)
          .select('id')
          .single();
    });
  }

  Future<bool> deleteItem(String id) {
    return _save('Could not delete the activity. Please try again.', () async {
      await supabase.from('activities').delete().eq('id', id);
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
      debugPrint('Changing activities failed: $error');
      _showError(userId, message);
      return false;
    }

    await load();
    return true;
  }

  /// Checks the activity before anything is sent.
  bool _isValid(Activity activity) {
    final problem =
        checkDuration(activity.durationMin) ??
        checkDistance(activity.distanceKm) ??
        checkActivityDate(activity.activityDate);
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

/// Returns the problem with a duration, or null when it is valid.
String? checkDuration(int? minutes) {
  if (minutes == null) return 'Enter the duration in minutes.';
  if (minutes <= 0) return 'The duration must be above 0.';
  if (minutes > 24 * 60) return 'A day has only 1440 minutes.';
  return null;
}

/// Returns the problem with a distance, or null when it is valid.
/// The distance is optional, so null is valid.
String? checkDistance(double? km) {
  if (km == null) return null;
  // 0.01 is the smallest distance the database can hold
  if (km < 0.01) return 'The distance must be above 0.';
  if (km >= 1000) return 'The distance must be below 1000 km.';
  return null;
}

/// Returns the problem with a date, or null when it is valid. Tests pass [now].
String? checkActivityDate(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  if (!date.isBefore(tomorrow)) return 'The date cannot be in the future.';
  return null;
}
