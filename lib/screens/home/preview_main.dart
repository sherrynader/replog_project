import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../notifiers/auth_notifier.dart';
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
        ...sampleOverrides(isEmpty: isEmpty),
      ],
      child: const MyApp(),
    ),
  );
}
