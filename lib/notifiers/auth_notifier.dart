import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/profile_storage.dart';

final authProvider = NotifierProvider<AuthNotifier, String?>(AuthNotifier.new);

/// The id of the logged-in user, or null when nobody is logged in.
/// Every Notifier watches this, so one user's data is dropped on log out.
final currentUserIdProvider = Provider<String?>(
  (ref) => ref.watch(authProvider),
);

/// Signs users up, in and out. The state is the id of the logged-in user.
/// signUp and logIn return null when they succeed, or the message to show.
class AuthNotifier extends Notifier<String?> {
  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  String? build() {
    // Supabase tells us about every log in and log out, so the state is
    // changed only here.
    final subscription = supabase.auth.onAuthStateChange.listen(
      (data) => state = data.session?.user.id,
      onError: (Object error) => debugPrint('Login session problem: $error'),
    );
    ref.onDispose(subscription.cancel);

    // Supabase saved the session on the phone, so the user stays logged in
    return supabase.auth.currentUser?.id;
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await supabase.auth.signUp(
        email: email.trim(),
        password: password,
        // ProfileNotifier uses this name to create the profile
        data: {'full_name': name.trim()},
      );
      // No session means that Confirm email is still on in Supabase
      if (response.session == null) {
        return 'Open the link we sent to your email, then log in.';
      }
      return null;
    } catch (error) {
      debugPrint('Sign up failed: $error');
      return authMessage(error);
    }
  }

  Future<String?> logIn({
    required String email,
    required String password,
  }) async {
    try {
      await supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } catch (error) {
      debugPrint('Log in failed: $error');
      return authMessage(error);
    }
  }

  /// The email of the logged-in user, or null.
  String? get email => supabase.auth.currentUser?.email;

  /// Changes the password. It logs in with the [current] one first, so nobody
  /// can change it on a phone that was left open.
  Future<String?> changePassword({
    required String current,
    required String newPassword,
  }) async {
    final email = this.email;
    if (email == null) return 'Please log in again.';

    final error = await logIn(email: email, password: current);
    if (error == 'Wrong email or password.') {
      return 'Your current password is wrong.';
    }
    if (error != null) return error;

    try {
      await supabase.auth.updateUser(UserAttributes(password: newPassword));
      return null;
    } catch (error) {
      debugPrint('Changing the password failed: $error');
      return authMessage(error);
    }
  }

  /// Logs out on this phone first, so it works without internet too.
  Future<void> logOut() async {
    try {
      await supabase.auth.signOut();
    } catch (error) {
      debugPrint('Telling Supabase about the log out failed: $error');
    }
    // The next user of this phone must not find the old profile
    await const ProfileStorage().delete();
  }
}

/// Turns an error from Supabase into a sentence the user understands.
String authMessage(Object error) {
  // Supabase uses this error when it could not be reached
  if (error is AuthRetryableFetchException) {
    return 'Could not connect. Check your internet and try again.';
  }

  final code = error is AuthException ? error.code : null;
  switch (code) {
    case 'invalid_credentials':
      return 'Wrong email or password.';
    case 'user_already_exists':
    case 'email_exists':
      return 'This email already has an account. Log in instead.';
    case 'email_not_confirmed':
      return 'Open the link we sent to your email first.';
    case 'email_address_invalid':
      return 'This email cannot be used. Try another one.';
    case 'same_password':
      return 'The new password must be different from the old one.';
    case 'weak_password':
      return 'This password is too easy to guess. Try a longer one.';
    case 'over_request_rate_limit':
    case 'over_email_send_rate_limit':
      return 'Too many tries. Wait a few minutes and try again.';
    default:
      return 'Something went wrong. Please try again.';
  }
}
