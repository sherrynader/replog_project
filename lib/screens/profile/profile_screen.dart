import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/progress_stats.dart';
import '../../models/profile.dart';
import '../../notifiers/auth_notifier.dart';
import '../../notifiers/profile_notifier.dart';
import '../../notifiers/tab_index_notifier.dart';
import '../../notifiers/theme_notifier.dart';
import '../../notifiers/weight_notifier.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/profile_menu_item.dart';
import '../../widgets/profile_stats.dart';
import '../../widgets/profile_status.dart';
import '../../widgets/track_circles.dart';

/// The Profile tab: photo, details and the menu with Log out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Stack(
            children: [
              _buildBlueTop(Theme.of(context).textTheme),
              // Starts higher, so the photo covers the edge of the blue block
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  profile == null ? 260 : 168,
                  20,
                  20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (profile == null)
                      const ProfileStatus()
                    else
                      ..._buildDetails(context, ref, profile),
                    const SizedBox(height: 16),
                    _buildMenu(context, ref, profile != null),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Like TopHeader, but with the circles around the photo.
  Widget _buildBlueTop(TextTheme textTheme) {
    return Container(
      width: double.infinity,
      height: 236,
      clipBehavior: Clip.antiAlias, // cuts the circles at the edge
      decoration: const BoxDecoration(
        color: AppColors.blue,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          const Positioned(
            top: 232 - 380 / 2,
            child: TrackCircles(
              color: AppColors.blueLane,
              sizes: [140, 200, 260, 320, 380],
            ),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 52, 24, 0),
              child: Text(
                'Profile',
                style: textTheme.displaySmall?.copyWith(
                  color: AppColors.surface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDetails(
    BuildContext context,
    WidgetRef ref,
    Profile profile,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final goal = fitnessGoals[profile.fitnessGoal];
    // Weights are newest first (Member 5)
    final weight = ref.watch(weightLogsProvider).items.firstOrNull;

    return [
      Center(child: ProfileAvatar(profile: profile)),
      const SizedBox(height: 16),
      Text(
        profile.fullName,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: textTheme.displaySmall,
      ),
      const SizedBox(height: 8),
      Text(
        goal == null ? 'No goal chosen yet' : 'Goal: ${goal.toLowerCase()}',
        textAlign: TextAlign.center,
        style: textTheme.bodyLarge?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 16),
      ProfileStats(
        height: profile.heightCm == null ? null : '${profile.heightCm} cm',
        weight: weight == null ? null : '${formatKg(weight.weightKg)} kg',
        level: fitnessLevels[profile.level],
      ),
    ];
  }

  Widget _buildMenu(BuildContext context, WidgetRef ref, bool hasProfile) {
    return Card(
      clipBehavior: Clip.antiAlias, // keeps the tap effect inside the corners
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            if (hasProfile)
              ProfileMenuItem(
                icon: Icons.edit_rounded,
                label: 'Edit profile',
                onTap: () => context.push('/profile/edit'),
              ),
            ProfileMenuItem(
              icon: Icons.flag_rounded,
              label: 'My goals',
              onTap: () => context.push('/goals'),
            ),
            SwitchListTile(
              secondary: const SizedBox(
                width: 48, // as wide as the icon tiles of the other rows
                child: Icon(Icons.dark_mode_rounded),
              ),
              title: Text(
                'Dark mode',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              value: ref.watch(themeModeProvider) == ThemeMode.dark,
              onChanged: (isOn) =>
                  ref.read(themeModeProvider.notifier).setDark(isOn),
            ),
            ProfileMenuItem(
              icon: Icons.logout_rounded,
              label: 'Log out',
              isWarning: true,
              onTap: () {
                // The next user starts on Home, not here
                ref.read(tabIndexProvider.notifier).select(0);
                ref.read(authProvider.notifier).logOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}
