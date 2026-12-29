import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_notifier.dart';

/// What we know about the logged-in user. It is failed when Supabase gave no
/// answer and this phone does not know the user yet.
enum UserRole { checking, user, admin, failed }

/// The role of the logged-in user, read from the protected admins table.
/// This only chooses which screens open. The database checks every request
/// again, so changing this value would not give anyone more rights.
final roleProvider = NotifierProvider<RoleNotifier, UserRole>(RoleNotifier.new);

/// The id of the logged-in admin, or null for everyone else.
/// Every admin Notifier watches this, so its data is dropped on log out.
final adminIdProvider = Provider<String?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  return ref.watch(roleProvider) == UserRole.admin ? userId : null;
});

class RoleNotifier extends Notifier<UserRole> {
  // Holds the id of the last normal user, so the app opens without internet.
  // It is never used to open the admin screens.
  static const _key = 'normal_user_id';

  String? _userId;

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  UserRole build() {
    // build() runs again when the user changes, so the answer is never kept.
    _userId = ref.watch(currentUserIdProvider);
    if (_userId == null) return UserRole.user;

    // Start asking right after build() has returned the first state.
    Future.microtask(load);
    return UserRole.checking;
  }

  /// Looks for the user in the admins table. Users can read only their own row.
  Future<void> load() async {
    final userId = _userId;
    if (!ref.mounted || userId == null) return;
    state = UserRole.checking;

    final role = await _ask(userId);
    // Ignore the answer if another user logged in while we waited.
    if (ref.mounted && userId == _userId) state = role;
  }

  Future<UserRole> _ask(String userId) async {
    final memory = await SharedPreferences.getInstance();
    try {
      final row = await supabase
          .from('admins')
          .select('id')
          .eq('id', userId)
          .eq('is_active', true)
          .maybeSingle() // null when the user is not in the table
          .timeout(const Duration(seconds: 5));

      if (row != null) {
        await memory.remove(_key);
        return UserRole.admin;
      }
      await memory.setString(_key, userId);
      return UserRole.user;
    } catch (error) {
      debugPrint('Checking the role failed: $error');
      // Before add_admin_portal.sql has run there is no table, so no admins
      if (error is PostgrestException && error.code == '404') {
        return UserRole.user;
      }
      // An unknown user must try again, because it could be an admin
      final isNormalUser = memory.getString(_key) == userId;
      return isNormalUser ? UserRole.user : UserRole.failed;
    }
  }
}
