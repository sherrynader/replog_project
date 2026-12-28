import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/list_state.dart';
import '../models/exercise.dart';
import 'auth_notifier.dart';

final exercisesProvider =
    NotifierProvider<ExercisesNotifier, ListState<Exercise>>(
      ExercisesNotifier.new,
    );

/// Holds the exercise library: the starter exercises and the user's own.
class ExercisesNotifier extends Notifier<ListState<Exercise>> {
  String? _userId;

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  ListState<Exercise> build() {
    // build() runs again when the user changes, so the old list is dropped.
    _userId = ref.watch(currentUserIdProvider);

    if (_userId == null) {
      return const ListState(); // logged out
    }

    // Start loading right after build() has returned the first state.
    Future.microtask(load);
    return const ListState(isLoading: true);
  }

  /// Loads every exercise the user may see, sorted by name.
  Future<void> load() async {
    final userId = _userId;
    if (!ref.mounted || userId == null) return;

    // Keep the old list on screen while the new one is loading.
    state = ListState(items: state.items, isLoading: true);

    try {
      // No filter is needed here: the security rules in the database return
      // only the starter exercises and the user's own.
      final rows = await supabase.from('exercises').select();

      final List<Exercise> exercises = [];
      for (final row in rows) {
        exercises.add(Exercise.fromMap(row));
      }
      _sortByName(exercises);

      // Ignore the answer if another user logged in while we waited.
      if (!_isCurrentUser(userId)) return;
      state = ListState(items: exercises);
    } catch (error) {
      debugPrint('Loading exercises failed: $error');
      if (!_isCurrentUser(userId)) return;
      state = ListState(
        items: state.items,
        error: 'Could not load exercises. Check your internet.',
      );
    }
  }

  bool _isCurrentUser(String userId) => ref.mounted && userId == _userId;

  /// Sorts from A to Z. Small and capital letters count as the same.
  void _sortByName(List<Exercise> exercises) {
    exercises.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
  }
}
