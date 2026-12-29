import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../notifiers/auth_notifier.dart';
import '../../notifiers/profile_notifier.dart';
import '../../widgets/admin/admin_avatar.dart';
import '../../widgets/admin/admin_header.dart';
import '../../widgets/admin/admin_tag.dart';
import '../../widgets/app_card.dart';
import '../../widgets/profile_menu_item.dart';

/// The Profile tab of an admin: who is logged in, and the account menu.
class AdminProfileScreen extends ConsumerWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final profile = ref.watch(profileProvider);
    final fullName = profile?.fullName ?? '';
    final name = fullName.isEmpty ? 'Admin' : fullName;
    final email = ref.read(authProvider.notifier).email ?? '';

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AdminHeader(title: 'Profile', subtitle: 'Your admin account'),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                spacing: 16,
                children: [
                  AppCard(
                    child: Row(
                      spacing: 16,
                      children: [
                        AdminAvatar(
                          name: name,
                          url: profile?.avatarUrl,
                          size: 80,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 6,
                            children: [
                              Text(name, style: textTheme.titleLarge),
                              Text(
                                email,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                              const AdminTag(
                                label: 'Administrator',
                                color: AppColors.orangeTint,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildMenu(context, ref),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenu(BuildContext context, WidgetRef ref) {
    return Card(
      clipBehavior: Clip.antiAlias, // keeps the tap effect inside the corners
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            ProfileMenuItem(
              icon: Icons.edit_rounded,
              label: 'Edit name and photo',
              onTap: () => context.push('/profile/edit'),
            ),
            ProfileMenuItem(
              icon: Icons.lock_rounded,
              label: 'Change password',
              onTap: () => context.push('/admin/password'),
            ),
            ProfileMenuItem(
              icon: Icons.logout_rounded,
              label: 'Log out',
              isWarning: true,
              onTap: ref.read(authProvider.notifier).logOut,
            ),
          ],
        ),
      ),
    );
  }
}
