import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/list_state.dart';
import '../core/picture_type.dart';
import '../models/exercise.dart';
import 'admin_role_notifier.dart';

final adminExercisesProvider =
    NotifierProvider<AdminExercisesNotifier, ListState<Exercise>>(
      AdminExercisesNotifier.new,
    );

/// Holds the shared exercises, archived ones too, and saves the admin's
/// changes to them. Users see the same rows in their Exercise Library.
class AdminExercisesNotifier extends Notifier<ListState<Exercise>> {
  String? _adminId;

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  ListState<Exercise> build() {
    _adminId = ref.watch(adminIdProvider);
    if (_adminId == null) return const ListState(); // not an admin

    // Start loading right after build() has returned the first state.
    Future.microtask(load);
    return const ListState(isLoading: true);
  }

  /// Loads every shared exercise, sorted by name.
  Future<void> load() async {
    final adminId = _adminId;
    if (!ref.mounted || adminId == null) return;
    state = ListState(items: state.items, isLoading: true);

    try {
      final rows = await supabase
          .from('exercises')
          .select()
          .isFilter('user_id', null); // no owner, so it is shared

      final exercises = rows.map(Exercise.fromMap).toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

      // Ignore the answer if the admin logged out while we waited.
      if (!_isCurrent(adminId)) return;
      state = ListState(items: exercises);
    } catch (error) {
      debugPrint('Loading shared exercises failed: $error');
      if (!_isCurrent(adminId)) return;
      state = ListState(
        items: state.items,
        error: 'Could not load exercises. Check your internet.',
      );
    }
  }

  /// Adds [exercise], or changes it when it has an id. A new [photo] is
  /// uploaded first. Returns null when it worked, or the message to show.
  Future<String?> save(Exercise exercise, {Uint8List? photo}) {
    return _change(() async {
      final values = exercise.toSharedMap();
      if (photo != null) values['image_url'] = await _uploadPhoto(photo);

      final table = supabase.from('exercises');
      if (exercise.id == null) {
        await table.insert(values);
      } else {
        // single() fails when the database did not change exactly one row.
        await table.update(values).eq('id', exercise.id!).select('id').single();
      }
    });
  }

  /// Hides an exercise from the library, or puts it back. Nothing is deleted,
  /// so old workouts keep their exercise.
  Future<String?> setArchived(String id, bool isArchived) {
    return _change(() async {
      await supabase
          .from('exercises')
          .update({'is_archived': isArchived})
          .eq('id', id)
          .select('id')
          .single();
    });
  }

  /// How many saved workouts use this exercise, or null if we cannot tell.
  Future<int?> countWorkouts(String id) async {
    try {
      final count = await supabase.rpc<int>(
        'admin_exercise_usage',
        params: {'p_exercise_id': id},
      );
      return count;
    } catch (error) {
      debugPrint('Counting the workouts failed: $error');
      return null;
    }
  }

  /// Runs one change, then loads the list again.
  Future<String?> _change(Future<void> Function() change) async {
    if (_adminId == null) return 'Only an admin can do this.';

    try {
      await change();
    } catch (error) {
      debugPrint('Changing a shared exercise failed: $error');
      return _message(error);
    }
    await load();
    return null;
  }

  /// Saves the photo under a new name and returns its web address.
  Future<String> _uploadPhoto(Uint8List photo) async {
    final type = pictureType(photo);
    final path = '${DateTime.now().microsecondsSinceEpoch}.$type';
    final media = supabase.storage.from('exercise-media');

    await media.uploadBinary(
      path,
      photo,
      fileOptions: FileOptions(
        contentType: type == 'jpg' ? 'image/jpeg' : 'image/$type',
      ),
    );
    return media.getPublicUrl(path);
  }

  String _message(Object error) {
    if (error is StorageException) {
      return 'Could not upload the photo. Please try again.';
    }
    final code = error is PostgrestException ? error.code : null;
    // The codes of Postgres for "this value must be unique" and "not allowed"
    if (code == '23505') return 'An exercise with this name already exists.';
    if (code == '42501') return 'Only an admin can do this.';
    return 'Could not save. Check your internet and try again.';
  }

  bool _isCurrent(String adminId) => ref.mounted && adminId == _adminId;
}
