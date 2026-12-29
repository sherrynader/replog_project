import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../core/app_dates.dart';
import '../../models/admin_user.dart';
import '../../notifiers/admin_users_notifier.dart';
import '../../widgets/admin/admin_avatar.dart';
import '../../widgets/admin/admin_tag.dart';
import '../../widgets/app_card.dart';
import '../../widgets/number_card.dart';
import '../../widgets/page_header.dart';
import '../../widgets/state_views.dart';

/// Everything an admin can see about one user. Nothing can be changed here.
class AdminUserDetailsScreen extends ConsumerWidget {
  const AdminUserDetailsScreen({super.key, required this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Found by id, so the user disappears from here after a log out too
    final user = ref
        .watch(adminUsersProvider)
        .items
        .where((user) => user.id == userId)
        .firstOrNull;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            PageHeader(
              color: AppColors.ink,
              laneColor: AppColors.inkLane,
              heading: 'User details',
              child: user == null
                  ? const SizedBox.shrink()
                  : _buildName(context, user),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: user == null
                  ? const EmptyView(
                      icon: Icons.person_off_rounded,
                      title: 'User not found',
                      message: 'Go back and choose another user.',
                    )
                  : _buildDetails(context, user),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildName(BuildContext context, AdminUser user) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      spacing: 16,
      children: [
        AdminAvatar(name: user.fullName, url: user.avatarUrl, size: 72),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text(
                user.displayName,
                style: textTheme.titleLarge?.copyWith(color: AppColors.surface),
              ),
              Text(
                user.email,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.blueTint,
                ),
              ),
              AdminTag(
                label: user.isActive() ? 'Active' : 'Inactive',
                color: user.isActive()
                    ? AppColors.tealTint
                    : Theme.of(context).scaffoldBackgroundColor,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetails(BuildContext context, AdminUser user) {
    final lastWorkout = user.lastWorkout;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: NumberCard(
                number: '${user.workoutCount}',
                label: 'Workouts',
                color: AppColors.blueTint,
              ),
            ),
            Expanded(
              child: NumberCard(
                number: '${user.totalMinutes}',
                unit: 'min',
                label: 'Total time',
                color: AppColors.tealTint,
              ),
            ),
          ],
        ),
        AppCard(
          child: Column(
            children: [
              _buildRow(context, 'Registered', formatDate(user.registeredAt)),
              Divider(
                height: 24,
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
              _buildRow(
                context,
                'Most recent workout',
                lastWorkout == null ? 'None yet' : formatDate(lastWorkout),
              ),
              Divider(
                height: 24,
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
              _buildRow(
                context,
                'Average workout',
                '${user.averageMinutes} min',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, String label, String value) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: textTheme.labelLarge,
          ),
        ),
      ],
    );
  }
}
