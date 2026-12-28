// Starter version from Member 2. Member 1 owns this file and can edit it.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The id of the signed-in user, or null when nobody is signed in.
final currentUserIdProvider = Provider<String?>((ref) {
  final auth = Supabase.instance.client.auth;
  final userId = auth.currentUser?.id;

  // Supabase sends an event each time someone logs in or out. When the user
  // is a different one, this provider runs again and returns the new id.
  final subscription = auth.onAuthStateChange.listen(
    (data) {
      if (data.session?.user.id != userId) ref.invalidateSelf();
    },
    // A failed session refresh (for example, no internet) arrives as an
    // error. Keep the current user instead of crashing.
    onError: (Object error) {},
  );

  // Stop listening when the provider is closed or runs again.
  ref.onDispose(subscription.cancel);

  return userId;
});
