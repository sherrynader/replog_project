import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../notifiers/profile_notifier.dart';
import '../../widgets/page_header.dart';
import '../../widgets/profile_form.dart';
import '../../widgets/profile_status.dart';

/// Changes the personal details and the photo.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            PageHeader(
              color: AppColors.blue,
              laneColor: AppColors.blueLane,
              heading: 'Edit profile',
              child: Text(
                'Your goal and level shape your suggested workouts.',
                style: textTheme.bodyLarge?.copyWith(color: AppColors.blueTint),
              ),
            ),
            // Keeps the button above the buttons or gesture line of the phone
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                // The form needs a loaded profile to fill its fields
                child: profile == null
                    ? const ProfileStatus()
                    : ProfileForm(profile: profile),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
