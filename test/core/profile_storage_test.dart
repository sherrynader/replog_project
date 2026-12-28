import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/profile_storage.dart';
import 'package:replog/models/profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const storage = ProfileStorage();
  final sara = Profile(
    id: 'u1',
    fullName: 'Sara Ahmed',
    birthDate: DateTime(2004, 3, 9),
    heightCm: 165,
    fitnessGoal: 'build_muscle',
    level: 'beginner',
  );

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('creates, reads, updates and deletes the profile', () async {
    expect(await storage.read('u1'), null);

    await storage.create(sara);
    expect((await storage.read('u1'))?.toMap(), sara.toMap());

    await storage.update(const Profile(id: 'u1', fullName: 'Sara Ali'));
    expect((await storage.read('u1'))?.fullName, 'Sara Ali');

    await storage.delete();
    expect(await storage.read('u1'), null);
  });

  test('never gives a user the profile of another user', () async {
    await storage.create(sara);
    expect(await storage.read('u2'), null);
  });
}
