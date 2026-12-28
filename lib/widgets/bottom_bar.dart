import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifiers/tab_index_notifier.dart';
import '../screens/home/home_colors.dart';
import 'bottom_bar_item.dart';

/// The floating ink pill with the five tabs.
class BottomBar extends ConsumerWidget {
  const BottomBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const tabs = [
      (icon: Icons.home_rounded, name: 'Home'),
      (icon: Icons.fitness_center_rounded, name: 'Workouts'),
      (icon: Icons.menu_book_rounded, name: 'Exercises'),
      (icon: Icons.directions_run_rounded, name: 'Activity'),
      (icon: Icons.person_rounded, name: 'Profile'),
    ];
    final selected = ref.watch(tabIndexProvider);

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Container(
        height: 64,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: HomeColors.ink,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (index, tab) in tabs.indexed)
              BottomBarItem(
                icon: tab.icon,
                name: tab.name,
                isSelected: index == selected,
                onTap: () =>
                    ref.read(tabIndexProvider.notifier).select(index),
              ),
          ],
        ),
      ),
    );
  }
}
