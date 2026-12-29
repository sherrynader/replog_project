import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_dates.dart';
import '../core/list_state.dart';
import '../core/weight_storage.dart';
import '../models/weight_log.dart';
import 'auth_notifier.dart';

final weightLogsProvider =
    NotifierProvider<WeightNotifier, ListState<WeightLog>>(WeightNotifier.new);

/// Holds the user's weight entries, newest first, one for each day, and does
/// every Supabase operation on them. addItem, editItem and deleteItem return
/// true when they succeed. When they fail, the message for the user is in
/// state.error.
class WeightNotifier extends Notifier<ListState<WeightLog>> {
  String? _userId;

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  // The copy on the phone. Tests replace this too.
  @protected
  WeightStorage get storage => WeightStorage.instance;

  // How long to wait for Supabase, so a weak connection cannot spin for ever
  @protected
  Duration get timeLimit => const Duration(seconds: 10);

  @override
  ListState<WeightLog> build() {
    // build() runs again when the user changes, so the old list is dropped.
    _userId = ref.watch(currentUserIdProvider);

    if (_userId == null) {
      return const ListState(); // logged out
    }

    // Start loading right after build() has returned the first state.
    Future.microtask(load);
    return const ListState(isLoading: true);
  }

  /// Shows the copy on the phone first, then loads the newest weights.
  Future<void> load() async {
    final userId = _userId;
    if (!ref.mounted || userId == null) return;

    state = ListState(items: state.items, isLoading: true);
    if (state.items.isEmpty) await _showSaved(userId);
    if (!_isCurrentUser(userId)) return;

    try {
      final rows = await supabase
          .from('weight_logs')
          .select()
          .eq('user_id', userId)
          .order('log_date', ascending: false)
          .timeout(timeLimit);

      // Ignore the answer if another user logged in while we waited.
      if (!_isCurrentUser(userId)) return;
      final logs = [for (final row in rows) WeightLog.fromMap(row)];
      state = ListState(items: logs);
      await _keepCopy(userId, logs);
    } catch (error) {
      debugPrint('Loading weights failed: $error');
      _showError(userId, 'Could not load your weights. Check your internet.');
    }
  }

  /// Shows the weights from the phone, so they can be read without internet.
  Future<void> _showSaved(String userId) async {
    try {
      final saved = await storage.read(userId);
      if (!_isCurrentUser(userId)) return;
      state = ListState(items: saved, isLoading: true);
    } catch (error) {
      // The weights still load from Supabase, so no error screen is needed
      debugPrint('Reading the saved weights failed: $error');
    }
  }

  /// A problem here is not shown, because the weights are safe in Supabase.
  Future<void> _keepCopy(String userId, List<WeightLog> logs) async {
    try {
      await storage.save(userId, logs);
    } catch (error) {
      debugPrint('Saving the weights on the phone failed: $error');
    }
  }

  Future<bool> addItem(WeightLog log) async {
    if (!_isValid(log)) return false;

    // Saving a day again changes that day's row instead of adding another
    final same = entryOn(state.items, log.logDate);

    return _save('Could not save your weight. Please try again.', () async {
      if (same == null) {
        await supabase
            .from('weight_logs')
            .insert(log.toMap())
            .timeout(timeLimit);
      } else {
        await _update(same.id!, log);
      }
    });
  }

  Future<bool> editItem(WeightLog log) async {
    if (!_isValid(log)) return false;

    // Moving an entry onto another day replaces what that day had
    final replaced = [
      for (final item in state.items)
        if (item.id != log.id && isToday(item.logDate, now: log.logDate)) item,
    ];

    return _save('Could not save your changes. Please try again.', () async {
      // The edit goes first, so a failure cannot lose the other entry
      await _update(log.id!, log);
      for (final item in replaced) {
        await _delete(item.id!);
      }
    });
  }

  Future<bool> deleteItem(String id) {
    return _save('Could not delete the weight. Please try again.', () async {
      await _delete(id);
    });
  }

  Future<void> _delete(String id) async {
    await supabase.from('weight_logs').delete().eq('id', id).timeout(timeLimit);
  }

  /// single() fails if no row was updated.
  Future<void> _update(String id, WeightLog log) async {
    await supabase
        .from('weight_logs')
        .update(log.toMap())
        .eq('id', id)
        .select('id')
        .single()
        .timeout(timeLimit);
  }

  /// Does one [change], then loads the list again so every screen is up to
  /// date. Keeps the list and shows [message] when the change fails.
  Future<bool> _save(String message, Future<void> Function() change) async {
    final userId = _userId;
    if (userId == null) return false;

    try {
      await change();
    } catch (error) {
      debugPrint('Changing weights failed: $error');
      // Without an answer the change may still have happened, so trying again
      // at once could save it twice
      _showError(
        userId,
        error is TimeoutException
            ? 'No answer. Pull down to check before trying again.'
            : message,
      );
      return false;
    }

    await load();
    return true;
  }

  bool _isValid(WeightLog log) {
    final problem = checkWeight(log.weightKg) ?? checkWeightDate(log.logDate);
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

/// The entry saved for [day], or null.
WeightLog? entryOn(List<WeightLog> items, DateTime day) {
  for (final item in items) {
    if (isToday(item.logDate, now: day)) return item;
  }
  return null;
}

/// Returns the problem with a weight, or null when it is valid.
String? checkWeight(double? kg) {
  if (kg == null) return 'Enter your weight in kg.';
  if (kg < 30 || kg > 300) return 'Weight must be from 30 to 300 kg.';
  return null;
}

/// Returns the problem with a date, or null when it is valid. Tests pass [now].
String? checkWeightDate(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  if (!date.isBefore(tomorrow)) return 'The date cannot be in the future.';
  return null;
}
