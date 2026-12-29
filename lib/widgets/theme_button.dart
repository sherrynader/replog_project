import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_colors.dart';
import '../notifiers/theme_notifier.dart';

/// The round moon or sun on Home that changes the whole app to dark or light.
class ThemeButton extends ConsumerWidget {
  const ThemeButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return IconButton(
      onPressed: () => ref.read(themeModeProvider.notifier).setDark(!isDark),
      tooltip: isDark ? 'Light mode' : 'Dark mode',
      icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
      color: AppColors.surface,
      style: IconButton.styleFrom(backgroundColor: AppColors.blueLane),
    );
  }
}
