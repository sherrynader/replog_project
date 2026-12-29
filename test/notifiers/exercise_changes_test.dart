import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/exercise_storage.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/exercises_notifier.dart';
import 'package:replog/notifiers/favorites_notifier.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Remembers what was changed on the phone, without a real database.
class FakeStorage extends ExerciseStorage {
  final List<String> changes = [];

  @override
  Future<List<Exercise>> read(String userId) async => [];

  @override
  Future<void> save(String userId, List<Exercise> exercises) async {}

  @override
  Future<void> add(Exercise exercise) async {
    changes.add('add ${exercise.id}');
  }

  @override
  Future<void> update(Exercise exercise) async {
    changes.add('update ${exercise.name}');
  }

  @override
  Future<void> delete(String id) async => changes.add('delete $id');
}

// The real Notifiers, but connected to the fake server below.
class TestExercisesNotifier extends ExercisesNotifier {
  TestExercisesNotifier(this.client, this.storage);
  final SupabaseClient client;

  @override
  final ExerciseStorage storage;

  @override
  SupabaseClient get supabase => client;
}

class TestFavoritesNotifier extends FavoritesNotifier {
  TestFavoritesNotifier(this.client);
  final SupabaseClient client;

  @override
  SupabaseClient get supabase => client;
}

void main() {
  late HttpServer server;
  late SupabaseClient client;
  late FakeStorage storage;
  late ProviderContainer container;
  late List<Map<String, dynamic>> exercises;
  late Set<String> favorites;
  late List<String> changes; // every insert, update and delete
  var isBroken = false; // makes every change fail

  String idFrom(String? filter) => (filter ?? '').replaceFirst('eq.', '');

  /// Keeps exercises and favourites in memory, and answers like Supabase.
  Future<void> answer(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    final query = request.uri.queryParameters;
    final isFavorites = request.uri.path.endsWith('favorite_exercises');
    final id = idFrom(query['id']);
    Object? result = <Object>[];
    var status = 200;

    if (request.method != 'GET') changes.add(request.method);
    if (request.method != 'GET' && isBroken) {
      status = 400;
      result = {'message': 'fake failure', 'code': '400'};
    } else if (isFavorites) {
      switch (request.method) {
        case 'GET':
          result = [
            for (final id in favorites) {'exercise_id': id},
          ];
        case 'POST':
          final saved = jsonDecode(body) as Map<String, dynamic>;
          favorites.add(saved['exercise_id'] as String);
        case 'DELETE':
          favorites.remove(idFrom(query['exercise_id']));
      }
    } else {
      switch (request.method) {
        case 'GET':
          result = exercises;
        case 'POST':
          final saved = jsonDecode(body) as Map<String, dynamic>;
          exercises.add({...saved, 'id': 'new', 'user_id': 'u1'});
          result = exercises.last;
        case 'PATCH':
          final row = exercises.firstWhere((row) => row['id'] == id);
          row.addAll(jsonDecode(body) as Map<String, dynamic>);
          result = row;
        case 'DELETE':
          exercises.removeWhere((row) => row['id'] == id);
          result = {'id': id};
      }
    }

    request.response.statusCode = status;
    request.response.headers.contentType = ContentType.json;
    request.response.write(jsonEncode(result));
    await request.response.close();
  }

  setUp(() async {
    isBroken = false;
    changes = [];
    favorites = {'starter'};
    exercises = [
      {'id': 'starter', 'name': 'Squat', 'muscle_group': 'legs'},
      {'id': 'mine', 'user_id': 'u1', 'name': 'Row', 'muscle_group': 'back'},
    ];
    server = await HttpServer.bind('localhost', 0);
    server.listen(answer);
    client = SupabaseClient('http://localhost:${server.port}', 'test-key');
    storage = FakeStorage();
    container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWithValue('u1'),
        exercisesProvider.overrideWith(
          () => TestExercisesNotifier(client, storage),
        ),
        favoriteIdsProvider.overrideWith(() => TestFavoritesNotifier(client)),
      ],
    );
    container.listen(exercisesProvider, (previous, next) {});
    container.listen(favoriteIdsProvider, (previous, next) {});
    await container.read(exercisesProvider.notifier).load();
    await container.read(favoriteIdsProvider.notifier).load();
  });

  tearDown(() async {
    container.dispose();
    await client.dispose();
    await server.close(force: true);
  });

  ExercisesNotifier notifier() => container.read(exercisesProvider.notifier);
  List<String> names() => [
    for (final item in container.read(exercisesProvider).items) item.name,
  ];

  test('adding saves the exercise and shows it in the list', () async {
    const plank = Exercise(name: 'Plank', muscleGroup: 'core');
    expect(await notifier().addItem(plank), isTrue);
    expect(names(), ['Plank', 'Row', 'Squat']);
  });

  test('editing changes the name everywhere', () async {
    const edited = Exercise(id: 'mine', name: 'Wide row', muscleGroup: 'back');
    expect(await notifier().editItem(edited), isTrue);
    expect(names(), ['Squat', 'Wide row']);
  });

  test('deleting removes the exercise', () async {
    expect(await notifier().deleteItem('mine'), isTrue);
    expect(names(), ['Squat']);
  });

  test('every change is also made in the copy on the phone', () async {
    await notifier().addItem(
      const Exercise(name: 'Plank', muscleGroup: 'core'),
    );
    await notifier().editItem(
      const Exercise(id: 'mine', name: 'Wide row', muscleGroup: 'back'),
    );
    await notifier().deleteItem('mine');
    expect(storage.changes, ['add new', 'update Wide row', 'delete mine']);

    isBroken = true; // a change that failed in Supabase is not copied
    await notifier().deleteItem('new');
    expect(storage.changes.length, 3);
  });

  test('a starter exercise cannot be changed or deleted', () async {
    const edited = Exercise(id: 'starter', name: 'X', muscleGroup: 'legs');
    expect(await notifier().editItem(edited), isFalse);
    expect(await notifier().deleteItem('starter'), isFalse);
    expect(changes, isEmpty); // nothing was sent
  });

  test('when saving fails, the list stays as it was', () async {
    isBroken = true;
    const plank = Exercise(name: 'Plank', muscleGroup: 'core');
    expect(await notifier().addItem(plank), isFalse);
    expect(await notifier().deleteItem('mine'), isFalse);
    expect(names(), ['Row', 'Squat']);
    expect(container.read(exercisesProvider).error, isNull);
  });

  test('a heart turns on and off, and both are saved', () async {
    final hearts = container.read(favoriteIdsProvider.notifier);
    expect(container.read(favoriteIdsProvider), {'starter'});

    final saving = hearts.toggle('mine');
    // The heart changes before the answer arrives.
    expect(container.read(favoriteIdsProvider), {'starter', 'mine'});
    expect(await hearts.toggle('mine'), isTrue); // a double tap is ignored
    expect(await saving, isTrue);
    expect(favorites, {'starter', 'mine'});
    expect(changes, ['POST']);

    expect(await hearts.toggle('starter'), isTrue);
    expect(container.read(favoriteIdsProvider), {'mine'});
    expect(favorites, {'mine'});
  });

  test('when a heart cannot be saved, it changes back', () async {
    isBroken = true;
    final hearts = container.read(favoriteIdsProvider.notifier);
    expect(await hearts.toggle('mine'), isFalse);
    expect(await hearts.toggle('starter'), isFalse);
    expect(container.read(favoriteIdsProvider), {'starter'});
  });
}
