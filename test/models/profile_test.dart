import 'package:flutter_test/flutter_test.dart';
import 'package:replog/models/profile.dart';

void main() {
  test('reads a row, and saves the same values without the id', () {
    final row = {
      'id': 'u1',
      'full_name': 'Sara Ahmed',
      'birth_date': '2004-03-09',
      'height_cm': 165.0,
      'fitness_goal': 'build_muscle',
      'level': 'beginner',
      'avatar_url': null,
    };
    final profile = Profile.fromMap(row);

    expect(profile.id, 'u1');
    expect(profile.heightCm, 165);
    expect(profile.birthDate, DateTime(2004, 3, 9));
    expect(profile.initial, 'S');
    expect(profile.toMap(), {...row, 'height_cm': 165}..remove('id'));
  });

  test('a new profile has only a name', () {
    final profile = Profile.fromMap({'id': 'u1', 'full_name': 'Sara'});

    expect(profile.birthDate, null);
    expect(profile.heightCm, null);
    expect(profile.toMap()['birth_date'], null);
  });

  test('an empty name still has something to show', () {
    expect(const Profile(id: 'u1', fullName: '').initial, '?');
  });
}
