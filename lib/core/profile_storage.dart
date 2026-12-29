import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';

/// Keeps a copy of the profile on the phone, so it opens without internet.
/// SharedPreferences stores text, so the profile is saved as JSON.
class ProfileStorage {
  const ProfileStorage();

  static const _key = 'saved_profile';

  /// Create: saves the first copy, after the first log in on this phone.
  Future<void> create(Profile profile) => _write(profile);

  /// Read: the saved profile of [userId], or null when there is none.
  Future<Profile?> read(String userId) async {
    final memory = await SharedPreferences.getInstance();
    final text = memory.getString(_key);
    if (text == null) return null;

    final profile = Profile.fromMap(jsonDecode(text) as Map<String, dynamic>);
    // Never show one user the profile of another
    return profile.id == userId ? profile : null;
  }

  /// Update: replaces the saved copy with the new values.
  Future<void> update(Profile profile) => _write(profile);

  /// Delete: removes the copy, when the user logs out.
  Future<void> delete() async {
    final memory = await SharedPreferences.getInstance();
    await memory.remove(_key);
  }

  Future<void> _write(Profile profile) async {
    final memory = await SharedPreferences.getInstance();
    // toMap() leaves the id out, so it is added here
    final text = jsonEncode({'id': profile.id, ...profile.toMap()});
    await memory.setString(_key, text);
  }
}
