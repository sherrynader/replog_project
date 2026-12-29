import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../notifiers/auth_notifier.dart';
import '../../notifiers/welcome_notifier.dart';
import '../home/main_shell.dart';
import 'login_screen.dart';
import 'welcome_screen.dart';

/// The first screen. It shows the five tabs to a logged-in user, and Welcome
/// or Login to everyone else. It changes by itself after a log in or log out.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authProvider) != null) return const MainShell();

    final welcomeSeen = ref.watch(welcomeSeenProvider);
    if (welcomeSeen == null) {
      return const ColoredBox(color: AppColors.blue); // for a split second
    }
    return welcomeSeen ? const LoginScreen() : const WelcomeScreen();
  }
}
