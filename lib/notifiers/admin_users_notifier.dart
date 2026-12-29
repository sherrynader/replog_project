import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/list_state.dart';
import '../models/admin_user.dart';
import 'admin_role_notifier.dart';

final adminUsersProvider =
    NotifierProvider<AdminUsersNotifier, ListState<AdminUser>>(
      AdminUsersNotifier.new,
    );

/// Holds the users for the Users tab. Admins can only read them.
class AdminUsersNotifier extends Notifier<ListState<AdminUser>> {
  String? _adminId;

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  ListState<AdminUser> build() {
    // build() runs again after a log out, so the users are dropped.
    _adminId = ref.watch(adminIdProvider);
    if (_adminId == null) return const ListState(); // not an admin

    // Start loading right after build() has returned the first state.
    Future.microtask(load);
    return const ListState(isLoading: true);
  }

  Future<void> load() async {
    final adminId = _adminId;
    if (!ref.mounted || adminId == null) return;
    state = ListState(items: state.items, isLoading: true);

    try {
      // A protected function in the database, which refuses other users
      final rows = await supabase.rpc<List<dynamic>>('admin_users');
      final users = [
        for (final row in rows) AdminUser.fromMap(row as Map<String, dynamic>),
      ];

      // Ignore the answer if the admin logged out while we waited.
      if (!_isCurrent(adminId)) return;
      state = ListState(items: users);
    } catch (error) {
      debugPrint('Loading the users failed: $error');
      if (!_isCurrent(adminId)) return;
      state = ListState(
        items: state.items,
        error: 'Could not load the users. Check your internet.',
      );
    }
  }

  bool _isCurrent(String adminId) => ref.mounted && adminId == _adminId;
}
