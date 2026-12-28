import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../core/list_state.dart';
import '../../models/profile.dart';
import '../../notifiers/auth_notifier.dart';
import '../../notifiers/profile_notifier.dart';
import 'sample_data.dart';

/// Temporary start file to try the tabs with made-up data, without a login.
/// Delete it once the Supabase project works for everyone.
/// Run with: flutter run -t lib/screens/home/preview_main.dart
/// On the web, add ?empty to the address to see a brand-new user.
void main() {
  final isEmpty = Uri.base.queryParameters.containsKey('empty');

  runApp(
    ProviderScope(
      overrides: [
        // AuthGate opens the tabs for this user
        authProvider.overrideWithBuild((ref, notifier) => 'preview'),
        profileProvider.overrideWithBuild(
          (ref, notifier) => const Profile(id: 'preview', fullName: 'Sara'),
        ),
        // No id, so the real providers stay empty
        currentUserIdProvider.overrideWithValue(null),
        if (isEmpty) ...[
          sampleWorkoutsProvider.overrideWithValue(const ListState()),
          sampleActivitiesProvider.overrideWithValue(const []),
          sampleWaterProvider.overrideWithValue(const []),
          sampleGoalProvider.overrideWithValue(null),
          sampleTargetWeightProvider.overrideWithValue(null),
        ],
      ],
      child: const MyApp(),
    ),
  );
}
