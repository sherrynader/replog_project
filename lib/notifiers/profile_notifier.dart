import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/profile_storage.dart';
import '../models/profile.dart';
import 'auth_notifier.dart';

final profileProvider = NotifierProvider<ProfileNotifier, Profile?>(
  ProfileNotifier.new,
);

/// Why the profile could not be loaded, or null when there is no problem.
/// The profile is still loading when both it and this message are null.
final profileErrorProvider = NotifierProvider<ProfileErrorNotifier, String?>(
  ProfileErrorNotifier.new,
);

class ProfileErrorNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void show(String? message) => state = message;
}

/// Holds the user's profile and does every Supabase operation on it.
/// A copy stays on the phone, so the profile opens without internet.
class ProfileNotifier extends Notifier<Profile?> {
  static const _storage = ProfileStorage();

  String? _userId;

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  Profile? build() {
    // build() runs again when the user changes, so the old profile is dropped.
    _userId = ref.watch(currentUserIdProvider);

    // Start loading right after build() has returned the first state.
    if (_userId != null) Future.microtask(load);
    return null;
  }

  /// Shows the copy on the phone first, then loads the newest profile.
  /// The first time, it creates the profile as well.
  Future<void> load() async {
    final userId = _userId;
    if (!ref.mounted || userId == null) return;
    _showError(null);

    try {
      final saved = await _storage.read(userId);
      if (!_isCurrentUser(userId)) return;
      if (saved != null) state ??= saved;

      final row = await supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle(); // null when there is no profile yet

      final profile = Profile.fromMap(row ?? await _create(userId));

      // Ignore the answer if another user logged in while we waited.
      if (!_isCurrentUser(userId)) return;
      state = profile;
      if (saved == null) {
        await _storage.create(profile);
      } else {
        await _storage.update(profile);
      }
    } catch (error) {
      debugPrint('Loading the profile failed: $error');
      // Without internet, keep showing the copy from the phone
      if (!_isCurrentUser(userId) || state != null) return;
      _showError('Could not load your profile. Check your internet.');
    }
  }

  /// Adds the profile of a new user, with the name typed on Register.
  /// If this fails, the next load() tries again, so no user is left without.
  Future<Map<String, dynamic>> _create(String userId) {
    final name = supabase.auth.currentUser?.userMetadata?['full_name'];
    return supabase
        .from('profiles')
        .insert({'id': userId, 'full_name': name ?? ''})
        .select()
        .single();
  }

  /// Saves [profile], and uploads [photo] first when the user picked one.
  /// Returns null when it succeeds, or the message to show.
  Future<String?> save(Profile profile, {Uint8List? photo}) async {
    final userId = _userId;
    if (userId == null) return 'Please log in again.';

    try {
      final values = profile.toMap();
      if (photo != null) {
        values['avatar_url'] = await _uploadPhoto(userId, photo);
      }
      final row = await supabase
          .from('profiles')
          .update(values)
          .eq('id', userId)
          .select()
          .single(); // fails if no row was updated

      if (_isCurrentUser(userId)) {
        state = Profile.fromMap(row);
        await _storage.update(state!);
      }
      return null;
    } catch (error) {
      debugPrint('Saving the profile failed: $error');
      if (error is StorageException) {
        return 'Could not upload the photo. Please try again.';
      }
      return 'Could not save. Check your internet and try again.';
    }
  }

  /// Puts the photo in the user's own folder and returns its web address.
  Future<String> _uploadPhoto(String userId, Uint8List photo) async {
    final path = '$userId/avatar.jpg';
    final avatars = supabase.storage.from('avatars');

    await avatars.uploadBinary(
      path,
      photo,
      // upsert replaces the old photo
      fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
    );

    // The address never changes, so without the time at the end the app
    // would keep showing the old photo from its memory
    final time = DateTime.now().millisecondsSinceEpoch;
    return '${avatars.getPublicUrl(path)}?v=$time';
  }

  bool _isCurrentUser(String userId) => ref.mounted && userId == _userId;

  void _showError(String? message) {
    ref.read(profileErrorProvider.notifier).show(message);
  }
}
