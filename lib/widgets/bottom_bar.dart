import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifiers/tab_index_notifier.dart';

/// The five tabs. Plain for now; the floating ink pill comes with the design.
class BottomBar extends ConsumerWidget {
  const BottomBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NavigationBar(
      selectedIndex: ref.watch(tabIndexProvider),
      onDestinationSelected: (index) =>
          ref.read(tabIndexProvider.notifier).select(index),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
        NavigationDestination(
          icon: Icon(Icons.fitness_center_rounded),
          label: 'Workouts',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_rounded),
          label: 'Exercises',
        ),
        NavigationDestination(
          icon: Icon(Icons.directions_run_rounded),
          label: 'Activity',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ],
    );
  }
}
