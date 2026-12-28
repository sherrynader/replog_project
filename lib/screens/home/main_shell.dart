import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../notifiers/tab_index_notifier.dart';
import '../../widgets/bottom_bar.dart';
import '../activity/activity_screen.dart';
import '../exercises/exercise_list_screen.dart';
import '../workouts/workout_history_screen.dart';
import 'home_screen.dart';
import 'home_theme.dart';
import 'placeholder_screen.dart';

/// The signed-in app: the open tab with the bottom bar under it.
class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(tabIndexProvider);

    return PopScope(
      // Back leaves the app only from Home; other tabs go to Home first
      canPop: tab == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) ref.read(tabIndexProvider.notifier).select(0);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        // IndexedStack keeps every tab alive, so scroll positions are not lost
        body: IndexedStack(
          index: tab,
          children: const [
            HomeTheme(child: HomeScreen()),
            HomeTheme(child: WorkoutHistoryScreen()),
            HomeTheme(child: ExerciseListScreen()),
            HomeTheme(child: ActivityScreen()),
            PlaceholderScreen(name: 'Profile', owner: 1),
          ],
        ),
        bottomNavigationBar: const HomeTheme(child: BottomBar()),
      ),
    );
  }
}
