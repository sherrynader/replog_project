import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_dates.dart';
import '../core/list_state.dart';
import '../models/weight_log.dart';

final weightLogsProvider =
    NotifierProvider<WeightNotifier, ListState<WeightLog>>(WeightNotifier.new);

/// Holds the user's weight entries, newest first, one for each day.
/// addItem, editItem and deleteItem return true when they succeed. When they
/// fail, the message for the user is in state.error.
class WeightNotifier extends Notifier<ListState<WeightLog>> {
  // Numbers new entries until the database does it.
  int _nextId = 4;

  @override
  ListState<WeightLog> build() {
    // Made-up entries until the weight_logs table is connected.
    // TODO: watch currentUserIdProvider (Member 1) before using real data.
    return ListState(
      items: [
        WeightLog(id: '3', weightKg: 62.5, logDate: DateTime(2026, 12, 26)),
        WeightLog(id: '2', weightKg: 63, logDate: DateTime(2026, 12, 12)),
        WeightLog(id: '1', weightKg: 64, logDate: DateTime(2026, 12, 1)),
      ],
    );
  }

  Future<bool> addItem(WeightLog log) async {
    if (!_isValid(log)) return false;

    // Saving a day again changes that day's entry, so its id is kept
    final same = entryOn(state.items, log.logDate);
    final saved = WeightLog(
      id: same?.id ?? '${_nextId++}',
      weightKg: log.weightKg,
      logDate: log.logDate,
    );
    _show([...state.items.where((item) => item.id != saved.id), saved]);
    return true;
  }

  Future<bool> editItem(WeightLog log) async {
    if (!_isValid(log)) return false;

    if (!state.items.any((item) => item.id == log.id)) {
      state = ListState(
        items: state.items,
        error: 'This weight could not be found.',
      );
      return false;
    }

    // Moving an entry onto another day replaces what that day had
    _show([
      for (final item in state.items)
        if (item.id != log.id && !isToday(item.logDate, now: log.logDate)) item,
      log,
    ]);
    return true;
  }

  Future<bool> deleteItem(String id) async {
    _show(state.items.where((item) => item.id != id).toList());
    return true;
  }

  bool _isValid(WeightLog log) {
    final problem = checkWeight(log.weightKg) ?? checkWeightDate(log.logDate);
    if (problem == null) return true;

    state = ListState(items: state.items, error: problem);
    return false;
  }

  /// Sorts newest first and clears any old error.
  void _show(List<WeightLog> items) {
    items.sort((a, b) => b.logDate.compareTo(a.logDate));
    state = ListState(items: items);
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
