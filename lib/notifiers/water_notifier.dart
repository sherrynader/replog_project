import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_dates.dart';
import '../core/list_state.dart';
import '../models/water_log.dart';
import 'auth_notifier.dart';

final waterLogsProvider = NotifierProvider<WaterNotifier, ListState<WaterLog>>(
  WaterNotifier.new,
);

/// Holds the water the user drank, the latest drink first, and does every
/// Supabase operation on it. Water has undo instead of an edit.
/// addItem and deleteItem return true when they succeed. When they fail, the
/// message for the user is in state.error.
class WaterNotifier extends Notifier<ListState<WaterLog>> {
  String? _userId;

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  ListState<WaterLog> build() {
    // build() runs again when the user changes, so the old list is dropped.
    _userId = ref.watch(currentUserIdProvider);

    if (_userId == null) {
      return const ListState(); // logged out
    }

    // Start loading right after build() has returned the first state.
    Future.microtask(load);
    return const ListState(isLoading: true);
  }

  /// Loads the water, the latest drink first.
  Future<void> load() async {
    final userId = _userId;
    if (!ref.mounted || userId == null) return;

    state = ListState(items: state.items, isLoading: true);

    try {
      final rows = await supabase
          .from('water_logs')
          .select()
          .eq('user_id', userId)
          .order('log_date', ascending: false)
          // Drinks of the same day are sorted by the time they were saved
          .order('created_at', ascending: false);

      final List<WaterLog> logs = [];
      for (final row in rows) {
        logs.add(WaterLog.fromMap(row));
      }

      // Ignore the answer if another user logged in while we waited.
      if (!_isCurrentUser(userId)) return;
      state = ListState(items: logs);
    } catch (error) {
      debugPrint('Loading water failed: $error');
      _showError(userId, 'Could not load your water.');
    }
  }

  Future<bool> addItem(WaterLog log) {
    return _save('Could not add the water.', () async {
      await supabase.from('water_logs').insert(log.toMap());
    });
  }

  Future<bool> deleteItem(String id) {
    return _save('Could not undo the water.', () async {
      await supabase.from('water_logs').delete().eq('id', id);
    });
  }

  /// Does one [change], then loads the list again so every screen is up to
  /// date. Keeps the list and shows [message] when the change fails.
  Future<bool> _save(String message, Future<void> Function() change) async {
    final userId = _userId;
    // A tap while the last one is still being saved does nothing.
    if (userId == null || state.isLoading) return false;

    // Loading turns the water buttons off until the change is saved.
    state = ListState(items: state.items, isLoading: true);

    try {
      await change();
    } catch (error) {
      debugPrint('Changing water failed: $error');
      _showError(userId, message);
      return false;
    }

    await load();
    return true;
  }

  bool _isCurrentUser(String? userId) => ref.mounted && userId == _userId;

  /// Keeps the list and adds a message, unless the user has changed.
  void _showError(String? userId, String message) {
    if (!_isCurrentUser(userId)) return;
    state = ListState(items: state.items, error: message);
  }
}

/// The latest drink of today, which undo removes, or null when there is none.
WaterLog? lastDrinkToday(List<WaterLog> logs, {DateTime? now}) {
  for (final log in logs) {
    if (isToday(log.logDate, now: now)) return log;
  }
  return null;
}
