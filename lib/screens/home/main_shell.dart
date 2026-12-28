import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../notifiers/tab_index_notifier.dart';
import '../../widgets/bottom_bar.dart';
import 'home_colors.dart';
import 'home_screen.dart';
import 'home_theme.dart';
import 'placeholder_screen.dart';

/// The signed-in app: the open tab with the bottom bar under it.
class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: HomeColors.background,
      // IndexedStack keeps every tab alive, so scroll positions are not lost
      body: IndexedStack(
        index: ref.watch(tabIndexProvider),
        children: const [
          HomeTheme(child: HomeScreen()),
          // TODO: WorkoutHistoryScreen, once the files it imports exist
          PlaceholderScreen(name: 'Workouts', owner: 3),
          PlaceholderScreen(name: 'Exercises', owner: 2),
          PlaceholderScreen(name: 'Activity', owner: 4),
          PlaceholderScreen(name: 'Profile', owner: 1),
        ],
      ),
      bottomNavigationBar: const HomeTheme(child: BottomBar()),
    );
  }
}
