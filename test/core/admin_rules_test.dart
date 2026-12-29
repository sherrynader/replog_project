import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/admin_filters.dart';
import 'package:replog/core/exercise_validators.dart';
import 'package:replog/core/picture_type.dart';
import 'package:replog/models/admin_stats.dart';
import 'package:replog/models/admin_user.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/screens/exercises/exercise_filter.dart';

final now = DateTime(2026, 12, 29, 15);

AdminUser user(
  String name, {
  int joined = 100,
  int? lastWorkout,
  int workouts = 0,
}) {
  return AdminUser(
    id: name,
    fullName: name,
    email: '${name.toLowerCase()}@mail.com',
    registeredAt: DateTime(2026, 12, 29 - joined, 10),
    lastWorkout: lastWorkout == null
        ? null
        : DateTime(2026, 12, 29 - lastWorkout),
    workoutCount: workouts,
  );
}

const bench = Exercise(
  id: '1',
  name: 'Bench press',
  muscleGroup: 'chest',
  equipment: 'Barbell',
);
const oldSquat = Exercise(
  id: '2',
  name: 'Squat',
  muscleGroup: 'legs',
  equipment: 'Barbell',
  isArchived: true,
);

void main() {
  group('users', () {
    final users = [
      user('Sara', joined: 6, lastWorkout: 6, workouts: 2),
      user('ali', joined: 7, lastWorkout: 7, workouts: 9),
      user('Mona', joined: 0),
    ];
    List<String> names(List<AdminUser> list) => [
      for (final item in list) item.fullName,
    ];

    test('active and recent include today and the 6 days before it', () {
      expect(names(filterUsers(users, filter: UserFilter.active, now: now)), [
        'Sara',
      ]);
      expect(names(filterUsers(users, filter: UserFilter.inactive, now: now)), [
        'Mona',
        'ali',
      ]);
      expect(names(filterUsers(users, filter: UserFilter.recent, now: now)), [
        'Mona',
        'Sara',
      ]);
    });

    test('search finds names and emails', () {
      expect(names(filterUsers(users, search: ' SAR ')), ['Sara']);
      expect(names(filterUsers(users, search: 'mona@mail')), ['Mona']);
    });

    test('sorting by date, name and workouts', () {
      expect(names(filterUsers(users)), ['Mona', 'Sara', 'ali']);
      expect(names(filterUsers(users, sort: UserSort.name)), [
        'ali',
        'Mona',
        'Sara',
      ]);
      expect(names(filterUsers(users, sort: UserSort.workouts)), [
        'ali',
        'Sara',
        'Mona',
      ]);
    });

    test('a user without a profile or workouts can be read', () {
      final empty = AdminUser.fromMap({
        'id': 'u',
        'full_name': '',
        'email': 'x@mail.com',
        'avatar_url': null,
        'registered_at': '2026-12-01T10:00:00+00:00',
        'workout_count': 0,
        'total_minutes': 0,
        'last_workout': null,
      });
      expect(empty.displayName, 'No name yet');
      expect(empty.averageMinutes, 0);
      expect(empty.isActive(now: now), false);
    });
  });

  group('statistics', () {
    final stats = AdminStats(
      today: DateTime(2026, 12, 29),
      totalUsers: 10,
      registrations: [
        (day: DateTime(2026, 12, 27), count: 3),
        (day: DateTime(2026, 12, 29), count: 1),
      ],
      workoutsByDay: [(day: DateTime(2026, 12, 28), count: 4)],
    );

    test('growth ends at the total and goes back in time', () {
      final growth = stats.userGrowth(4);
      expect(growth.map((day) => day.count), [6, 9, 9, 10]);
      expect(growth.first.day, DateTime(2026, 12, 26));
      expect(stats.userGrowth(90).length, 90);
    });

    test('a week has 7 days from Saturday, empty days included', () {
      final week = stats.workoutsInWeek(DateTime(2026, 12, 26));
      expect(week.map((day) => day.count), [0, 0, 4, 0, 0, 0, 0]);
    });
  });

  group('exercises', () {
    test('archived ones leave the library and the picker', () {
      expect(filterExercises([bench, oldSquat]), [bench]);
    });

    test('the admin filters by muscle, equipment and archived', () {
      const all = [bench, oldSquat];
      expect(filterSharedExercises(all), [bench]);
      expect(filterSharedExercises(all, archived: true), [oldSquat]);
      expect(filterSharedExercises(all, muscle: 'legs'), isEmpty);
      expect(filterSharedExercises(all, equipment: 'Barbell'), [bench]);
      expect(filterSharedExercises(all, search: 'BENCH'), [bench]);
      expect(equipmentChoices(all), ['Barbell']);
    });

    test('a picture link is used as it is, a folder gets 0.jpg', () {
      Exercise withImage(String url) =>
          Exercise(name: 'A', muscleGroup: 'legs', imageUrl: url);
      expect(withImage('https://a.b/c.GIF?v=1').photoUrl, endsWith('?v=1'));
      expect(withImage('https://a.b/Squat').photoUrl, endsWith('Squat/0.jpg'));
    });

    test('works before the SQL file adds the new columns', () {
      final row = {'id': '1', 'name': 'Squat', 'muscle_group': 'legs'};
      final exercise = Exercise.fromMap(row);
      expect(exercise.isArchived, false);
      expect(exercise.difficulty, null);
      // A user's own exercise never sends the admin columns
      expect(exercise.toMap().keys, isNot(contains('difficulty')));
      expect(exercise.toSharedMap()['user_id'], null);
    });
  });

  group('the exercise form', () {
    test('a name is needed and cannot be used twice', () {
      expect(checkExerciseName(' ', []), isNotNull);
      expect(checkExerciseName(' bench PRESS', [bench]), contains('already'));
      expect(checkExerciseName('squat', [oldSquat]), contains('Restore'));
      expect(checkExerciseName('Row', [bench]), null);
    });

    test('instructions need a real sentence', () {
      expect(checkInstructions(''), isNotNull);
      expect(checkInstructions('Go'), isNotNull);
      expect(checkInstructions('Lower the bar slowly.'), null);
    });

    test('links must be safe and lead to a file', () {
      expect(checkPictureLink(''), null);
      expect(checkPictureLink('https://a.com/b.png'), null);
      expect(checkPictureLink('http://a.com/b.png'), isNotNull);
      expect(checkPictureLink('https://a.com/page'), isNotNull);
      expect(checkPictureLink('https://a.b/F', saved: 'https://a.b/F'), null);
      expect(checkVideoLink('https://a.com/b.MP4'), null);
      expect(checkVideoLink('https://youtube.com/watch?v=1'), isNotNull);
      expect(checkVideoLink('not a link'), isNotNull);
    });

    test('the kind of picture comes from the file itself', () {
      Uint8List file(List<int> start) =>
          Uint8List.fromList([...start, ...List.filled(12, 0)]);
      expect(pictureType(file([0xFF, 0xD8])), 'jpg');
      expect(pictureType(file([0x89, 0x50, 0x4E, 0x47])), 'png');
      expect(pictureType(file('GIF89a'.codeUnits)), 'gif');
      expect(pictureType(file('RIFF0000WEBP'.codeUnits)), 'webp');
      expect(pictureType(file('%PDF'.codeUnits)), null);
      expect(pictureType(Uint8List(0)), null);
    });
  });
}
