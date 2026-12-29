import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../notifiers/admin_tab_notifier.dart';
import '../../widgets/admin/admin_bottom_bar.dart';
import 'admin_dashboard_screen.dart';
import 'admin_exercises_screen.dart';
import 'admin_profile_screen.dart';
import 'admin_users_screen.dart';

/// The app for admins: the open admin tab with the admin bar under it.
/// AuthGate opens it, and only after Supabase said the user is an admin.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(adminTabProvider);

    return PopScope(
      // Back leaves the app only from Dashboard; other tabs go there first
      canPop: tab == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) ref.read(adminTabProvider.notifier).select(0);
      },
      child: Scaffold(
        // IndexedStack keeps every tab alive, so a search is not lost
        body: IndexedStack(
          index: tab,
          children: const [
            AdminDashboardScreen(),
            AdminUsersScreen(),
            AdminExercisesScreen(),
            AdminProfileScreen(),
          ],
        ),
        bottomNavigationBar: const AdminBottomBar(),
      ),
    );
  }
}
