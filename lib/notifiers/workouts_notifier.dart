import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/list_state.dart';
import '../models/workout.dart';
import '../models/workout_exercise.dart';
import 'auth_notifier.dart';

final workoutsProvider = NotifierProvider<WorkoutsNotifier, ListState<Workout>>(
  WorkoutsNotifier.new,
);

/// Only the workouts that were done. Goals, records and charts use these, so
/// a workout saved for later does not count yet.
final doneWorkoutsProvider = Provider<List<Workout>>((ref) {
  final workouts = ref.watch(workoutsProvider).items;
  return workouts.where((workout) => !workout.isPlanned).toList();
});

/// The workouts saved for later.
final plannedWorkoutsProvider = Provider<List<Workout>>((ref) {
  final workouts = ref.watch(workoutsProvider).items;
  return workouts.where((workout) => workout.isPlanned).toList();
});

/// Holds the user's workouts and does every Supabase operation on them.
/// addItem, editItem and deleteItem return true when they succeed. When they
/// fail, the message for the user is in state.error.
class WorkoutsNotifier extends Notifier<ListState<Workout>> {
  String? _userId;

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  ListState<Workout> build() {
    // build() runs again when the user changes, so the old list is dropped.
    _userId = ref.watch(currentUserIdProvider);

    if (_userId == null) {
      return const ListState(); // logged out
    }

    // Start loading right after build() has returned the first state.
    Future.microtask(load);
    return const ListState(isLoading: true);
  }

  /// Loads the workouts together with their exercises, newest first.
  Future<void> load() async {
    final userId = _userId;
    if (!ref.mounted || userId == null) return;

    state = ListState(items: state.items, isLoading: true);

    try {
      final rows = await supabase
          .from('workouts')
          .select('*, workout_exercises(*)')
          .eq('user_id', userId)
          .order('workout_date', ascending: false)
          .order('id');

      final List<Workout> workouts = [];
      for (final row in rows) {
        workouts.add(Workout.fromMap(row));
      }

      // Ignore the answer if another user logged in while we waited.
      if (!_isCurrentUser(userId)) return;
      state = ListState(items: workouts);
    } catch (error) {
      debugPrint('Loading workouts failed: $error');
      _showError(userId, 'Could not load workouts. Please try again.');
    }
  }

  /// Saves a new workout, then its exercises.
  Future<bool> addItem(Workout workout) async {
    final userId = _userId;
    if (!_canSave(userId, workout)) return false;

    String? newId;
    try {
      final row = await supabase
          .from('workouts')
          .insert(workout.toMap())
          .select('id')
          .single();
      newId = row['id'] as String;

      await _insertExercises(newId, workout.exercises);
    } catch (error) {
      debugPrint('Adding the workout failed: $error');
      var message = 'Could not save the workout. Please try again.';

      // The workout was saved but its exercises were not, so remove it.
      if (newId != null) {
        try {
          await supabase.from('workouts').delete().eq('id', newId);
        } catch (error) {
          debugPrint('Removing the half-saved workout failed: $error');
          message =
              'The workout was saved without its exercises. '
              'Please delete it from your history.';
          await load();
        }
      }

      _showError(userId, message);
      return false;
    }

    await load();
    return true;
  }

  /// Updates a workout and replaces all of its exercises.
  /// These are separate requests, not one transaction, so if a later one
  /// fails we try to put the original workout back.
  Future<bool> editItem(Workout workout) async {
    final userId = _userId;
    if (!_canSave(userId, workout)) return false;

    final workoutId = workout.id;
    final original = _findWorkout(workoutId);
    if (workoutId == null || original == null) {
      _showError(userId, 'This workout could not be found.');
      return false;
    }

    var hasChanged = false;
    try {
      // single() fails if no row was updated
      await supabase
          .from('workouts')
          .update(workout.toMap())
          .eq('id', workoutId)
          .select('id')
          .single();
      hasChanged = true;

      await _replaceExercises(workoutId, workout.exercises);
    } catch (error) {
      debugPrint('Editing the workout failed: $error');
      var message = 'Could not save your changes. Please try again.';

      if (hasChanged) {
        final isRestored = await _restore(workoutId, original);
        if (!isRestored) {
          message =
              'Your changes were only partly saved. '
              'Please check this workout and save it again.';
        }
        await load();
      }

      _showError(userId, message);
      return false;
    }

    await load();
    return true;
  }

  /// Deletes a workout. The database deletes its exercises by itself.
  Future<bool> deleteItem(String workoutId) async {
    final userId = _userId;
    if (userId == null) return false;

    try {
      await supabase.from('workouts').delete().eq('id', workoutId);
    } catch (error) {
      debugPrint('Deleting the workout failed: $error');
      _showError(userId, 'Could not delete the workout. Please try again.');
      return false;
    }

    await load();
    return true;
  }

  Future<void> _insertExercises(
    String workoutId,
    List<WorkoutExercise> exercises,
  ) async {
    final List<Map<String, dynamic>> rows = [];
    for (final exercise in exercises) {
      final row = exercise.toMap();
      row['workout_id'] = workoutId;
      rows.add(row);
    }
    await supabase.from('workout_exercises').insert(rows);
  }

  Future<void> _replaceExercises(
    String workoutId,
    List<WorkoutExercise> exercises,
  ) async {
    await supabase
        .from('workout_exercises')
        .delete()
        .eq('workout_id', workoutId);
    await _insertExercises(workoutId, exercises);
  }

  /// Puts the original workout back. Returns false if that fails too.
  Future<bool> _restore(String workoutId, Workout original) async {
    try {
      await supabase
          .from('workouts')
          .update(original.toMap())
          .eq('id', workoutId);
      await _replaceExercises(workoutId, original.exercises);
      return true;
    } catch (error) {
      debugPrint('Restoring the workout failed: $error');
      return false;
    }
  }

  Workout? _findWorkout(String? workoutId) {
    for (final workout in state.items) {
      if (workout.id == workoutId) return workout;
    }
    return null;
  }

  /// Checks the user and the workout before anything is sent.
  bool _canSave(String? userId, Workout workout) {
    if (userId == null) return false;

    final problem = checkWorkout(workout);
    if (problem != null) {
      _showError(userId, problem);
      return false;
    }
    return true;
  }

  bool _isCurrentUser(String? userId) => ref.mounted && userId == _userId;

  /// Keeps the list and adds a message, unless the user has changed.
  void _showError(String? userId, String message) {
    if (!_isCurrentUser(userId)) return;
    state = ListState(items: state.items, error: message);
  }
}

/// Returns the first problem in a workout, or null when it is valid.
String? checkWorkout(Workout workout) {
  if (workout.title.trim().isEmpty) return 'Enter a workout title.';
  if (workout.workoutDate.isAfter(DateTime.now())) {
    return 'The date cannot be in the future.';
  }
  if (workout.durationMin < 0) return 'The duration cannot be negative.';
  if (workout.exercises.isEmpty) return 'Add at least one exercise.';

  for (final exercise in workout.exercises) {
    if (exercise.sets <= 0) return 'Sets must be above 0.';
    if (exercise.reps <= 0) return 'Reps must be above 0.';
    if (exercise.weightKg < 0) return 'Weight must be 0 or more.';
    if (exercise.weightKg > maxWeightKg) return 'The weight is too high.';
  }
  return null;
}
