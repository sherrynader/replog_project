import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../notifiers/admin_tab_notifier.dart';
import '../bottom_bar_item.dart';

/// The same floating bar as in the normal app, with the four admin tabs.
class AdminBottomBar extends ConsumerWidget {
  const AdminBottomBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const tabs = [
      (icon: Icons.insights_rounded, name: 'Dashboard'),
      (icon: Icons.group_rounded, name: 'Users'),
      (icon: Icons.fitness_center_rounded, name: 'Exercises'),
      (icon: Icons.person_rounded, name: 'Profile'),
    ];
    final selected = ref.watch(adminTabProvider);

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Container(
        height: 64,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (index, tab) in tabs.indexed)
              // Only the open tab may shrink to the room that is left
              Flexible(
                flex: index == selected ? 1 : 0,
                child: BottomBarItem(
                  icon: tab.icon,
                  name: tab.name,
                  isSelected: index == selected,
                  onTap: () =>
                      ref.read(adminTabProvider.notifier).select(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
