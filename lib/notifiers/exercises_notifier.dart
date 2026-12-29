import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/exercise_storage.dart';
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

  // The copy on the phone. Tests replace this too.
  @protected
  ExerciseStorage get storage => const ExerciseStorage();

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

  /// Shows the copy on the phone first, then loads the newest exercises.
  Future<void> load() async {
    final userId = _userId;
    if (!ref.mounted || userId == null) return;

    // Keep the old list on screen while the new one is loading.
    state = ListState(items: state.items, isLoading: true);
    if (state.items.isEmpty) await _showSaved(userId);
    if (!_isCurrentUser(userId)) return;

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
      await _changeCopy(() => storage.save(userId, exercises));
    } catch (error) {
      debugPrint('Loading exercises failed: $error');
      if (!_isCurrentUser(userId)) return;
      state = ListState(
        items: state.items,
        error: 'Could not load exercises. Check your internet.',
      );
    }
  }

  /// Shows the exercises from the phone, so the list opens without internet.
  Future<void> _showSaved(String userId) async {
    try {
      final saved = await storage.read(userId);
      if (!_isCurrentUser(userId)) return;
      state = ListState(items: saved, isLoading: true);
    } catch (error) {
      // The list still loads from Supabase, so no error screen is needed.
      debugPrint('Reading the saved exercises failed: $error');
    }
  }

  /// Runs one change on the copy on the phone. A problem there is not shown,
  /// because the exercise is already safe in Supabase.
  Future<void> _changeCopy(Future<void> Function() change) async {
    try {
      await change();
    } catch (error) {
      debugPrint('Saving the exercises on the phone failed: $error');
    }
  }

  /// Saves a new exercise. Returns true when it worked.
  Future<bool> addItem(Exercise exercise) {
    return _save('Adding', () async {
      // The database fills in the id and the owner, and returns the new row.
      final row = await supabase
          .from('exercises')
          .insert(exercise.toMap())
          .select()
          .single();
      await _changeCopy(() => storage.add(Exercise.fromMap(row)));
    });
  }

  /// Saves the changes to one of the user's own exercises.
  Future<bool> editItem(Exercise exercise) async {
    if (!_canChange(exercise.id)) return false;

    return _save('Editing', () async {
      // single() fails when the database did not change exactly one row.
      final row = await supabase
          .from('exercises')
          .update(exercise.toMap())
          .eq('id', exercise.id!)
          .select()
          .single();
      await _changeCopy(() => storage.update(Exercise.fromMap(row)));
    });
  }

  /// Deletes one of the user's own exercises.
  Future<bool> deleteItem(String id) async {
    if (!_canChange(id)) return false;

    return _save('Deleting', () async {
      await supabase
          .from('exercises')
          .delete()
          .eq('id', id)
          .select('id')
          .single();
      await _changeCopy(() => storage.delete(id));
    });
  }

  /// Runs one change, then loads the list again. When the change fails, the
  /// list stays as it was and the screen gets false.
  Future<bool> _save(String action, Future<void> Function() change) async {
    if (_userId == null) return false;

    try {
      await change();
    } catch (error) {
      debugPrint('$action the exercise failed: $error');
      return false;
    }

    await load();
    return true;
  }

  /// Starter exercises belong to nobody, so the app may not change them.
  /// The security rules in the database check this again.
  bool _canChange(String? id) {
    return state.items.any((item) => item.id == id && item.isMine);
  }

  bool _isCurrentUser(String userId) => ref.mounted && userId == _userId;

  /// Sorts from A to Z. Small and capital letters count as the same.
  void _sortByName(List<Exercise> exercises) {
    exercises.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
  }
}
