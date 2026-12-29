import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/notifiers/admin_dashboard_notifier.dart';
import 'package:replog/notifiers/admin_exercises_notifier.dart';
import 'package:replog/notifiers/admin_role_notifier.dart';
import 'package:replog/notifiers/admin_users_notifier.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/fake_account.dart';

late SupabaseClient client;

// The real Notifiers, but connected to the fake server below.
class TestRole extends RoleNotifier {
  @override
  SupabaseClient get supabase => client;
}

class TestUsers extends AdminUsersNotifier {
  @override
  SupabaseClient get supabase => client;
}

class TestDashboard extends AdminDashboardNotifier {
  @override
  SupabaseClient get supabase => client;
}

class TestExercises extends AdminExercisesNotifier {
  @override
  SupabaseClient get supabase => client;
}

void main() {
  late HttpServer server;
  late ProviderContainer container;
  var isAdmin = true;
  var hasTable = true;
  String? errorCode; // the server refuses changes with this code
  final List<String> requests = [];
  final List<Object?> bodies = [];

  Object answerTo(String name) => switch (name) {
    'admins' =>
      isAdmin
          ? [
              {'user_id': 'u1'},
            ]
          : <Object>[],
    'admin_users' => [
      {
        'id': 'u2',
        'full_name': 'Sara',
        'email': 'sara@mail.com',
        'avatar_url': null,
        'registered_at': '2026-12-01T10:00:00+00:00',
        'workout_count': 2,
        'total_minutes': 61,
        'last_workout': '2026-12-20',
      },
    ],
    'admin_dashboard' => {
      'total_users': 1,
      'active_users': 0,
      'total_workouts': 2,
      'total_exercises': 30,
      'new_users_this_week': 0,
      'workouts_this_week': 0,
      'total_minutes': 61,
      'average_minutes': 31,
      'registrations': [
        {'day': '2026-12-01', 'count': 1},
      ],
      'workouts_by_day': <Object>[],
      'top_exercises': [
        {'name': 'Squat', 'count': 2},
      ],
      'muscle_groups': [
        {'name': 'legs', 'count': 5},
      ],
    },
    'admin_exercise_usage' => 3,
    _ => [
      {'id': '1', 'name': 'Squat', 'muscle_group': 'legs'},
    ],
  };

  Future<void> answer(HttpRequest request) async {
    final name = request.uri.pathSegments.last;
    final bytes = await request.fold<List<int>>([], (all, part) => all + part);
    requests.add('${request.method} ${request.uri.path}');
    final isJson = request.headers.contentType?.subType == 'json';
    bodies.add(
      isJson && bytes.isNotEmpty ? jsonDecode(utf8.decode(bytes)) : null,
    );

    final response = request.response;
    response.headers.contentType = ContentType.json;
    final isChange = request.method == 'POST' || request.method == 'PATCH';
    if (name == 'admins' && !hasTable) {
      response.statusCode = 404;
      response.write(jsonEncode({'message': 'no table', 'code': 'PGRST205'}));
    } else if (errorCode != null && isChange) {
      response.statusCode = 400;
      response.write(jsonEncode({'message': 'no', 'code': errorCode}));
    } else if (request.uri.path.contains('/storage/')) {
      response.write(jsonEncode({'Key': 'exercise-media/x', 'Id': 'x'}));
    } else {
      var body = answerTo(name);
      final accept = request.headers.value('accept') ?? '';
      if (accept.contains('pgrst.object') && body is List) body = body.first!;
      response.write(jsonEncode(body));
    }
    await response.close();
  }

  /// Waits until [isDone], for at most five seconds.
  Future<void> until(bool Function() isDone) async {
    for (int i = 0; i < 500 && !isDone(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(isDone(), true);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    isAdmin = true;
    hasTable = true;
    errorCode = null;
    requests.clear();
    bodies.clear();
    server = await HttpServer.bind('localhost', 0);
    server.listen(answer);
    client = SupabaseClient('http://localhost:${server.port}', 'key');
    container = ProviderContainer(
      overrides: [
        authProvider.overrideWith(() => FakeAuthNotifier(userId: 'u1')),
        roleProvider.overrideWith(TestRole.new),
        adminUsersProvider.overrideWith(TestUsers.new),
        adminDashboardProvider.overrideWith(TestDashboard.new),
        adminExercisesProvider.overrideWith(TestExercises.new),
      ],
    );
    container.listen(roleProvider, (old, now) {});
    container.listen(adminUsersProvider, (old, now) {});
    container.listen(adminDashboardProvider, (old, now) {});
    container.listen(adminExercisesProvider, (old, now) {});
  });

  tearDown(() async {
    container.dispose();
    await client.dispose();
    await server.close(force: true);
  });

  Future<AdminExercisesNotifier> openExercises() async {
    await until(() => container.read(adminExercisesProvider).items.isNotEmpty);
    return container.read(adminExercisesProvider.notifier);
  }

  test('an admin loads the numbers, and log out drops all of them', () async {
    expect(container.read(roleProvider), UserRole.checking); // still asking
    await openExercises();
    await until(() => container.read(adminUsersProvider).items.isNotEmpty);
    await until(() => container.read(adminDashboardProvider).items.isNotEmpty);
    expect(container.read(adminUsersProvider).items.single.averageMinutes, 31);
    expect(
      container.read(adminDashboardProvider).items.single.topExercises.first,
      (name: 'Squat', count: 2),
    );

    await container.read(authProvider.notifier).logOut();
    await container.pump();
    expect(container.read(roleProvider), UserRole.user);
    expect(container.read(adminUsersProvider).items, isEmpty);
    expect(container.read(adminDashboardProvider).items, isEmpty);
    expect(container.read(adminExercisesProvider).items, isEmpty);
  });

  test('a normal user never asks for admin data', () async {
    isAdmin = false;
    await until(() => container.read(roleProvider) == UserRole.user);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(requests, ['GET /rest/v1/admins']);
    final notifier = container.read(adminExercisesProvider.notifier);
    expect(
      await notifier.save(const Exercise(name: 'A', muscleGroup: 'legs')),
      'Only an admin can do this.',
    );
    expect(requests.length, 1);
  });

  test('without an answer, only a known normal user gets in', () async {
    await server.close(force: true);
    UserRole role() => container.read(roleProvider);
    await until(() => role() != UserRole.checking);
    expect(role(), UserRole.failed);

    // This phone saw before that u1 is a normal user
    SharedPreferences.setMockInitialValues({'normal_user_id': 'u1'});
    await container.read(roleProvider.notifier).load();
    expect(role(), UserRole.user);
  }, timeout: const Timeout(Duration(seconds: 20)));

  test('before the SQL file has run, everyone is a normal user', () async {
    hasTable = false;
    await until(() => container.read(roleProvider) != UserRole.checking);
    expect(container.read(roleProvider), UserRole.user);
  });

  test('a new exercise has no owner, and its photo is uploaded', () async {
    final notifier = await openExercises();
    final photo = Uint8List.fromList([0xFF, 0xD8, ...List.filled(20, 0)]);
    const exercise = Exercise(
      name: 'Row',
      muscleGroup: 'back',
      difficulty: 'beginner',
    );
    expect(await notifier.save(exercise, photo: photo), null);

    expect(requests.any((r) => r.contains('/storage/v1/object')), true);
    final body =
        bodies[requests.indexOf('POST /rest/v1/exercises')]
            as Map<String, dynamic>;
    expect(body.containsKey('user_id'), true);
    expect(body['user_id'], null);
    expect(body['difficulty'], 'beginner');
    expect(body['image_url'], contains('/public/exercise-media/'));
    expect(body['image_url'], endsWith('.jpg'));
  });

  test('archiving changes one column and deletes nothing', () async {
    final notifier = await openExercises();
    expect(await notifier.countWorkouts('1'), 3);
    expect(await notifier.setArchived('1', true), null);

    final index = requests.indexOf('PATCH /rest/v1/exercises');
    expect(bodies[index], {'is_archived': true});
    expect(requests.any((r) => r.startsWith('DELETE')), false);
  });

  test('errors from the database become clear messages', () async {
    final notifier = await openExercises();
    const exercise = Exercise(id: '1', name: 'Squat', muscleGroup: 'legs');

    errorCode = '23505';
    expect(await notifier.save(exercise), contains('already exists'));
    errorCode = '42501';
    expect(await notifier.save(exercise), contains('Only an admin'));
    errorCode = 'PGRST000';
    expect(await notifier.save(exercise), contains('Could not save'));
    expect(await notifier.countWorkouts('1'), null);
  });
}
