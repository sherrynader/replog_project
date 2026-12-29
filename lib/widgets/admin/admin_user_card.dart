import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_dates.dart';
import '../../models/admin_user.dart';
import '../app_card.dart';
import 'admin_avatar.dart';
import 'admin_tag.dart';

/// One user on the Users tab. Tapping it opens the details.
class AdminUserCard extends StatelessWidget {
  const AdminUserCard({super.key, required this.user, required this.onTap});

  final AdminUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final count = user.workoutCount;

    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: 16,
        children: [
          AdminAvatar(name: user.fullName, url: user.avatarUrl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(user.displayName, style: textTheme.titleLarge),
                Text(
                  user.email,
                  style: muted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text('Joined ${formatDate(user.registeredAt)}', style: muted),
                const SizedBox(height: 2),
                // Goes on two lines when the text is large
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    AdminTag(
                      label: user.isActive() ? 'Active' : 'Inactive',
                      color: user.isActive()
                          ? AppColors.tealTint
                          : Theme.of(context).scaffoldBackgroundColor,
                    ),
                    AdminTag(
                      label: '$count ${count == 1 ? 'workout' : 'workouts'}',
                      color: AppColors.blueTint,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
