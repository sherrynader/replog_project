import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../notifiers/admin_role_notifier.dart';
import '../../notifiers/auth_notifier.dart';
import '../../notifiers/questions_notifier.dart';
import '../../notifiers/welcome_notifier.dart';
import '../../widgets/state_views.dart';
import '../admin/admin_shell.dart';
import '../home/main_shell.dart';
import 'login_screen.dart';
import 'questions_screen.dart';
import 'welcome_screen.dart';

/// The first screen. It shows the five tabs to a logged-in user, the admin
/// tabs to an admin, and Welcome or Login to everyone else. It changes by itself after a log in or log out.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authProvider) != null) {
      return switch (ref.watch(roleProvider)) {
        UserRole.checking => const Scaffold(body: LoadingView()),
        UserRole.admin => const AdminShell(),
        UserRole.user => _buildUser(ref),
        UserRole.failed => _buildFailed(ref),
      };
    }

    final welcomeSeen = ref.watch(welcomeSeenProvider);
    if (welcomeSeen == null) {
      return const ColoredBox(color: AppColors.blue); // for a split second
    }
    return welcomeSeen ? const LoginScreen() : const WelcomeScreen();
  }

  /// A new user answers a few questions first, then sees the tabs.
  Widget _buildUser(WidgetRef ref) {
    return switch (ref.watch(needsQuestionsProvider)) {
      null => const Scaffold(body: LoadingView()), // still loading the profile
      true => const QuestionsScreen(),
      false => const MainShell(),
    };
  }

  /// Logged in, but Supabase did not say whether this is an admin.
  Widget _buildFailed(WidgetRef ref) {
    return Scaffold(
      body: ErrorView(
        message: 'Could not open your account. Check your internet.',
        onRetry: ref.read(roleProvider.notifier).load,
      ),
      bottomNavigationBar: SafeArea(
        child: TextButton(
          onPressed: ref.read(authProvider.notifier).logOut,
          child: const Text('Log out'),
        ),
      ),
    );
  }
}
