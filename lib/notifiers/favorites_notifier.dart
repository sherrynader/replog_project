import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_notifier.dart';

final favoriteIdsProvider = NotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);

/// Holds the ids of the user's favourite exercises.
/// A Set keeps each id only once and finds one quickly.
class FavoritesNotifier extends Notifier<Set<String>> {
  String? _userId;

  // Hearts that are being saved now, so a double tap is not sent twice.
  final Set<String> _savingIds = {};

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  Set<String> build() {
    // build() runs again when the user changes, so old hearts disappear.
    _userId = ref.watch(currentUserIdProvider);
    _savingIds.clear();

    if (_userId != null) Future.microtask(load);
    return {};
  }

  /// Loads the ids of the user's favourites.
  Future<void> load() async {
    final userId = _userId;
    if (!ref.mounted || userId == null) return;

    try {
      final rows = await supabase
          .from('favorite_exercises')
          .select('exercise_id')
          .eq('user_id', userId);

      if (!_isCurrentUser(userId)) return;
      state = {for (final row in rows) row['exercise_id'] as String};
    } catch (error) {
      // The list still works without hearts, so no error screen is needed.
      debugPrint('Loading favourites failed: $error');
    }
  }

  /// Turns a heart on or off. Returns false when it could not be saved.
  Future<bool> toggle(String exerciseId) async {
    final userId = _userId;
    if (userId == null) return false;
    if (_savingIds.contains(exerciseId)) return true; // still saving

    final isFavorite = !state.contains(exerciseId);
    _savingIds.add(exerciseId);
    _setFavorite(exerciseId, isFavorite); // change the heart at once

    try {
      final table = supabase.from('favorite_exercises');
      if (isFavorite) {
        // Like insert, but fine when the favourite is already saved.
        await table.upsert({
          'user_id': userId,
          'exercise_id': exerciseId,
        }, ignoreDuplicates: true);
      } else {
        await table
            .delete()
            .eq('user_id', userId)
            .eq('exercise_id', exerciseId);
      }
      if (_isCurrentUser(userId)) _savingIds.remove(exerciseId);
      return true;
    } catch (error) {
      debugPrint('Saving the favourite failed: $error');
      if (_isCurrentUser(userId)) {
        _savingIds.remove(exerciseId);
        _setFavorite(exerciseId, !isFavorite); // change the heart back
      }
      return false;
    }
  }

  /// Always makes a new Set. Riverpod compares the old and new state, so
  /// changing the old Set would not update the screen.
  void _setFavorite(String exerciseId, bool isFavorite) {
    final newIds = {...state};
    if (isFavorite) {
      newIds.add(exerciseId);
    } else {
      newIds.remove(exerciseId);
    }
    state = newIds;
  }

  bool _isCurrentUser(String userId) => ref.mounted && userId == _userId;
}
