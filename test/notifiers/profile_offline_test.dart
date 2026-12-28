import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/profile_storage.dart';
import 'package:replog/models/profile.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/profile_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Fails every time it needs Supabase, as if there is no internet.
class OfflineProfileNotifier extends ProfileNotifier {
  @override
  SupabaseClient get supabase => throw Exception('No internet');
}

void main() {
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWithValue('u1'),
        profileProvider.overrideWith(OfflineProfileNotifier.new),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('without internet, the copy on the phone is shown', () async {
    const saved = Profile(id: 'u1', fullName: 'Sara Ahmed', heightCm: 165);
    await const ProfileStorage().create(saved);

    await container.read(profileProvider.notifier).load();
    expect(container.read(profileProvider)?.fullName, 'Sara Ahmed');
    expect(container.read(profileErrorProvider), null);
  });

  test('without internet and without a copy, there is an error', () async {
    await container.read(profileProvider.notifier).load();
    expect(container.read(profileProvider), null);
    expect(container.read(profileErrorProvider), isNotNull);
  });

  test('saving without internet gives a message', () async {
    container.read(profileProvider);
    final message = await container
        .read(profileProvider.notifier)
        .save(const Profile(id: 'u1', fullName: 'Sara'));
    expect(message, 'Could not save. Check your internet and try again.');
  });
}
