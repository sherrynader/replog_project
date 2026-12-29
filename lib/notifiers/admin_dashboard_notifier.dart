import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_dates.dart';
import '../core/list_state.dart';
import '../models/admin_stats.dart';
import 'admin_role_notifier.dart';

/// The list holds one item, the statistics, or is empty before they load.
final adminDashboardProvider =
    NotifierProvider<AdminDashboardNotifier, ListState<AdminStats>>(
      AdminDashboardNotifier.new,
    );

/// Loads every number and chart of the dashboard with one request.
class AdminDashboardNotifier extends Notifier<ListState<AdminStats>> {
  String? _adminId;

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  ListState<AdminStats> build() {
    // build() runs again after a log out, so the numbers are dropped.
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
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      // A protected function in the database, which refuses other users
      final row = await supabase.rpc<Map<String, dynamic>>(
        'admin_dashboard',
        params: {
          'p_today': toDatabaseDate(today),
          'p_week_start': toDatabaseDate(startOfWeek(today)),
        },
      );

      // Ignore the answer if the admin logged out while we waited.
      if (!_isCurrent(adminId)) return;
      state = ListState(items: [AdminStats.fromMap(row, today)]);
    } catch (error) {
      debugPrint('Loading the dashboard failed: $error');
      if (!_isCurrent(adminId)) return;
      state = ListState(
        items: state.items,
        error: 'Could not load the dashboard. Check your internet.',
      );
    }
  }

  bool _isCurrent(String adminId) => ref.mounted && adminId == _adminId;
}
