import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/exercises_notifier.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The real Notifier, but connected to the fake server below.
class TestExercisesNotifier extends ExercisesNotifier {
  TestExercisesNotifier(this.client);

  final SupabaseClient client;

  @override
  SupabaseClient get supabase => client;
}

void main() {
  late HttpServer server;
  late SupabaseClient client;
  var isBroken = false;
  final List<String> requests = [];

  /// Answers like Supabase does for the exercises table.
  Future<void> answer(HttpRequest request) async {
    requests.add('${request.method} ${request.uri.path}');
    final response = request.response;
    response.statusCode = isBroken ? 400 : 200;
    response.headers.contentType = ContentType.json;
    response.write(
      jsonEncode(
        isBroken
            ? {'message': 'fake failure', 'code': '400'}
            : [
                {'id': '1', 'name': 'squat', 'muscle_group': 'legs'},
                {'id': '2', 'name': 'Plank', 'muscle_group': 'core'},
              ],
      ),
    );
    await response.close();
  }

  setUp(() async {
    isBroken = false;
    requests.clear();
    server = await HttpServer.bind('localhost', 0);
    server.listen(answer);
    client = SupabaseClient('http://localhost:${server.port}', 'test-key');
  });

  tearDown(() async {
    await client.dispose();
    await server.close(force: true);
  });

  ProviderContainer makeContainer(String? userId) {
    final container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWithValue(userId),
        exercisesProvider.overrideWith(() => TestExercisesNotifier(client)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(exercisesProvider, (previous, next) {});
    return container;
  }

  /// Waits until loading has finished, then returns the state.
  Future<ListState<Exercise>> finished(ProviderContainer container) async {
    while (container.read(exercisesProvider).isLoading) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    return container.read(exercisesProvider);
  }

  test('loads the exercises and sorts them by name', () async {
    final container = makeContainer('u1');
    expect(container.read(exercisesProvider).isLoading, isTrue);

    final state = await finished(container);
    expect(state.items.map((exercise) => exercise.name), ['Plank', 'squat']);
    expect(state.error, isNull);
    expect(requests, ['GET /rest/v1/exercises']);
  });

  test('shows a short error, and load() works again later', () async {
    isBroken = true;
    final container = makeContainer('u1');

    var state = await finished(container);
    expect(state.items, isEmpty);
    expect(state.error, 'Could not load exercises. Check your internet.');

    isBroken = false;
    await container.read(exercisesProvider.notifier).load();
    state = container.read(exercisesProvider);
    expect(state.items, hasLength(2));
    expect(state.error, isNull);
  });

  test('loads nothing when nobody is signed in', () async {
    final container = makeContainer(null);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(container.read(exercisesProvider).items, isEmpty);
    expect(container.read(exercisesProvider).isLoading, isFalse);
    expect(requests, isEmpty);
  });
}
