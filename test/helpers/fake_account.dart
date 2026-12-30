import 'package:flutter/foundation.dart';
import 'package:replog/models/profile.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/profile_notifier.dart';

/// Logs in and out in memory, so the screens can be tested without Supabase.
class FakeAuthNotifier extends AuthNotifier {
  FakeAuthNotifier({this.userId, this.error});

  final String? userId;

  /// The message to answer with, or null to succeed.
  String? error;
  int calls = 0;

  @override
  String? build() => userId;

  @override
  String? get email => userId == null ? null : 'sara@mail.com';

  @override
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) => _enter();

  @override
  Future<String?> logIn({required String email, required String password}) =>
      _enter();

  /// The new password that was saved by a reset.
  String? resetTo;

  @override
  Future<String?> sendResetCode(String email) async => error;

  @override
  Future<String?> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    if (error == null) resetTo = newPassword;
    return _enter();
  }

  @override
  Future<void> logOut() async => state = null;

  Future<String?> _enter() async {
    calls++;
    if (error == null) state = 'u1';
    return error;
  }
}

/// Keeps one profile in memory.
class FakeProfileNotifier extends ProfileNotifier {
  FakeProfileNotifier(this.profile);

  final Profile? profile;
  Profile? saved;
  Uint8List? savedPhoto;

  @override
  Profile? build() => profile;

  @override
  Future<String?> save(Profile profile, {Uint8List? photo}) async {
    saved = profile;
    savedPhoto = photo;
    state = profile;
    return null;
  }
}
