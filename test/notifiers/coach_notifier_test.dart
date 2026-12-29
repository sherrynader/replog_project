import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/activity.dart';
import 'package:replog/models/chat_message.dart';
import 'package:replog/notifiers/activities_notifier.dart';
import 'package:replog/notifiers/coach_notifier.dart';
import 'package:replog/notifiers/goals_notifier.dart';
import 'package:replog/notifiers/water_notifier.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/activity_app.dart';
import '../helpers/fake_workouts_notifier.dart';

class TestCoachNotifier extends CoachNotifier {
  TestCoachNotifier(this.client);

  final SupabaseClient client;

  @override
  SupabaseClient get supabase => client;
}

void main() {
  late HttpServer server;
  late SupabaseClient client;
  late ProviderContainer container;

  // What the fake function answers, and what it received
  var status = 200;
  Object reply = {};
  Completer<void>? hold;
  final List<Map<String, dynamic>> received = [];

  setUp(() async {
    status = 200;
    reply = {'answer': 'Drink some water.'};
    hold = null;
    received.clear();

    server = await HttpServer.bind('localhost', 0);
    server.listen((request) async {
      expect(request.uri.path, '/functions/v1/ai-coach');
      received.add(jsonDecode(await utf8.decoder.bind(request).join()));
      await hold?.future;
      request.response.statusCode = status;
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode(reply));
      await request.response.close();
    });
    client = SupabaseClient('http://localhost:${server.port}', 'test-key');
  });

  tearDown(() async {
    await client.dispose();
    await server.close(force: true);
  });

  void open({bool isLoading = false, String? waterError}) {
    container = ProviderContainer.test(
      overrides: [
        ...serverOverrides(
          client,
          FakeWorkoutsNotifier(const ListState()),
        ).take(1), // only the signed-in user
        activitiesProvider.overrideWithBuild(
          (ref, notifier) => ListState(
            isLoading: isLoading,
            items: [
              Activity(
                type: ActivityType.walk,
                durationMin: 42,
                activityDate: DateTime.now(),
              ),
            ],
          ),
        ),
        waterLogsProvider.overrideWithBuild(
          (ref, notifier) => ListState(error: waterError),
        ),
        goalsProvider.overrideWithBuild((ref, notifier) => const ListState()),
        goalProgressProvider.overrideWithValue([]),
        coachProvider.overrideWith(() => TestCoachNotifier(client)),
      ],
    );
    container.listen(coachProvider, (previous, next) {});
  }

  ListState<ChatMessage> state() => container.read(coachProvider);
  Future<bool> ask(String text) =>
      container.read(coachProvider.notifier).ask(text);

  test('sends the question with the data, and adds the answer', () async {
    open();
    final first = ask(' How am I doing? ');
    expect(state().items.single.text, 'How am I doing?');
    expect(state().isLoading, isTrue);
    expect(await ask('A second tap'), isFalse);

    expect(await first, isTrue);
    expect(state().items.map((m) => m.text), [
      'How am I doing?',
      'Drink some water.',
    ]);
    expect(received.single['summary'], contains('Walk, 42 min'));

    // The next question sends the chat so far, so the coach remembers it
    await ask('And tomorrow?');
    expect(received.last['messages'], hasLength(3));
    expect(received.last['messages'][1]['is_user'], isFalse);
  });

  test('a failure shows a message and removes the question', () async {
    open();
    status = 502;
    expect(await ask('Hello'), isFalse);
    expect(state().items, isEmpty);
    expect(state().error, contains('could not answer'));

    status = 429;
    expect(await ask('Hello'), isFalse);
    expect(state().error, contains('busy'));

    status = 200;
    reply = {'something': 'else'};
    expect(await ask('Hello'), isFalse);
    expect(state().error, contains('could not answer'));
  });

  test('sends nothing when empty or while the data is loading', () async {
    open(isLoading: true);
    expect(await ask('   '), isFalse);
    expect(state().error, isNull);
    expect(await ask('Hello'), isFalse);
    expect(state().error, contains('not loaded yet'));
    expect(received, isEmpty);
  });

  test('sends nothing when the data could not be loaded', () async {
    open(waterError: 'Could not load your water.');
    expect(await ask('Hello'), isFalse);
    expect(state().error, contains('not loaded yet'));
    expect(received, isEmpty);
  });

  test('another user never sees the old chat', () async {
    open();
    hold = Completer();
    final question = ask('Hello');
    container.read(testUserProvider.notifier).change('u2');
    expect(state().items, isEmpty);

    hold!.complete();
    expect(await question, isFalse);
    expect(state().items, isEmpty);
  });
}
