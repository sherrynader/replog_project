import 'package:flutter_riverpod/misc.dart';
import 'package:replog/models/profile.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/profile_notifier.dart';

/// Lets a test skip the login, so AuthGate opens the tabs right away.
final List<Override> loggedIn = [
  authProvider.overrideWithBuild((ref, notifier) => 'u1'),
  profileProvider.overrideWithBuild(
    (ref, notifier) => const Profile(
      id: 'u1',
      fullName: 'Sara',
      fitnessGoal: 'stay_fit', // so the first questions are not asked
    ),
  ),
  // No id, so the tabs with real data do not need Supabase
  currentUserIdProvider.overrideWithValue(null),
];
