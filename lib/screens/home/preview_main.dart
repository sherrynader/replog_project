import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../core/list_state.dart';
import '../../notifiers/auth_notifier.dart';
import 'sample_data.dart';

/// Temporary start file to try Member 5's screens before main.dart has a
/// ProviderScope. Delete it once Member 1 adds one.
/// Run with: flutter run -t lib/screens/home/preview_main.dart
/// On the web, add ?empty to the address to see a brand-new user.
void main() {
  final isEmpty = Uri.base.queryParameters.containsKey('empty');

  runApp(
    ProviderScope(
      overrides: [
        // Nobody is signed in, so the real providers stay empty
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
