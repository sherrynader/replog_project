import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/weight_storage.dart';
import 'package:replog/models/weight_log.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/weight_notifier.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/fake_activity_server.dart';

/// Keeps the copy in a list, because tests have no phone to save it on.
class FakeStorage extends WeightStorage {
  FakeStorage([this.saved = const [], this.isBroken = false]);

  List<WeightLog> saved;
  final bool isBroken;

  @override
  Future<List<WeightLog>> read(String userId) async {
    if (isBroken) throw Exception('No storage');
    return saved;
  }

  @override
  Future<void> save(String userId, List<WeightLog> logs) async {
    if (isBroken) throw Exception('No storage');
    saved = logs;
  }
}

class TestWeightNotifier extends WeightNotifier {
  TestWeightNotifier(this.client, this.storage);

  final SupabaseClient client;

  @override
  final WeightStorage storage;

  @override
  SupabaseClient get supabase => client;

  @override
  Duration get timeLimit => const Duration(milliseconds: 300);
}

void main() {
  late FakeActivityServer server;
  late SupabaseClient client;

  late FakeStorage storage;

  setUp(() async {
    storage = FakeStorage();
    server = FakeActivityServer();
    server.tables['weight_logs'] = [];
    await server.start();
    client = SupabaseClient(server.url, 'test-key');
    addTearDown(client.dispose);
    addTearDown(server.stop);
  });

  void seed(String id, double kg, String date, {String user = 'u1'}) {
    server.seed('weight_logs', {'weight_kg': kg, 'log_date': date}, user: user);
    server.tables['weight_logs']!.last['id'] = id;
  }

  /// Signs in as [user] and waits for the first load.
  Future<ProviderContainer> start({String? user = 'u1'}) async {
    final container = ProviderContainer.test(
      overrides: [
        currentUserIdProvider.overrideWithValue(user),
        weightLogsProvider.overrideWith(
          () => TestWeightNotifier(client, storage),
        ),
      ],
    );
    container.listen(weightLogsProvider, (_, _) {});
    while (container.read(weightLogsProvider).isLoading) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    return container;
  }

  List<double> weights(ProviderContainer container) => [
    for (final log in container.read(weightLogsProvider).items) log.weightKg,
  ];

  WeightLog log(double kg, int day, {String? id}) =>
      WeightLog(id: id, weightKg: kg, logDate: DateTime(2026, 12, day));

  test('accepts 30 to 300 kg only', () {
    expect(checkWeight(30), null);
    expect(checkWeight(300), null);
    expect(checkWeight(29.9), isNotNull);
    expect(checkWeight(300.1), isNotNull);
    expect(checkWeight(null), isNotNull);
  });

  test('accepts today but not tomorrow', () {
    final now = DateTime(2026, 12, 31, 8);

    expect(checkWeightDate(DateTime(2026, 12, 31, 23), now: now), null);
    expect(checkWeightDate(DateTime(2027, 1, 1), now: now), isNotNull);
  });

  test('loads only this user, newest first', () async {
    seed('a', 64, '2026-12-01');
    seed('b', 62.5, '2026-12-26');
    seed('c', 90, '2026-12-20', user: 'u2');

    expect(weights(await start()), [62.5, 64]);
  });

  test('asks for nothing when logged out', () async {
    final container = await start(user: null);

    expect(weights(container), isEmpty);
    expect(
      await container.read(weightLogsProvider.notifier).deleteItem('a'),
      isFalse,
    );
    expect(server.requests, isEmpty);
  });

  test('saves a new day as a new row', () async {
    final container = await start();

    final isSaved = await container
        .read(weightLogsProvider.notifier)
        .addItem(log(61, 20));

    expect(isSaved, isTrue);
    expect(server.tables['weight_logs']!.single['log_date'], '2026-12-20');
    expect(weights(container), [61]);
  });

  test('saving a day again changes its row', () async {
    seed('a', 64, '2026-12-20');
    final container = await start();

    await container.read(weightLogsProvider.notifier).addItem(log(61, 20));

    expect(server.tables['weight_logs']!.length, 1);
    expect(weights(container), [61]);
  });

  test('moving an entry onto another day replaces that day', () async {
    seed('a', 64, '2026-12-01');
    seed('b', 63, '2026-12-12');
    final container = await start();

    await container
        .read(weightLogsProvider.notifier)
        .editItem(log(65, 12, id: 'a'));

    expect(weights(container), [65]);
    expect(server.tables['weight_logs']!.single['id'], 'a');
  });

  test('deletes a row', () async {
    seed('a', 64, '2026-12-01');
    final container = await start();

    await container.read(weightLogsProvider.notifier).deleteItem('a');

    expect(server.tables['weight_logs'], isEmpty);
    expect(weights(container), isEmpty);
  });

  test('refuses a wrong weight before sending anything', () async {
    final container = await start();
    server.requests.clear();

    final isSaved = await container
        .read(weightLogsProvider.notifier)
        .addItem(log(10, 20));

    expect(isSaved, isFalse);
    expect(server.requests, isEmpty);
    expect(container.read(weightLogsProvider).error, contains('30 to 300'));
  });

  test('keeps the list and says so when saving fails', () async {
    seed('a', 64, '2026-12-01');
    final container = await start();
    server.failures.add('POST weight_logs');

    final isSaved = await container
        .read(weightLogsProvider.notifier)
        .addItem(log(61, 20));

    expect(isSaved, isFalse);
    expect(weights(container), [64]);
    expect(
      container.read(weightLogsProvider).error,
      'Could not save your weight. Please try again.',
    );
  });

  test('keeps a copy of what it loaded', () async {
    seed('a', 64, '2026-12-01');

    await start();

    expect(storage.saved.single.weightKg, 64);
  });

  test('without internet, the copy on the phone is shown', () async {
    storage = FakeStorage([log(63, 12, id: 'a')]);
    server.failures.add('GET weight_logs');

    final container = await start();

    expect(weights(container), [63]);
    expect(container.read(weightLogsProvider).error, isNotNull);
  });

  test('a problem with the phone storage does not stop loading', () async {
    storage = FakeStorage([], true);
    seed('a', 64, '2026-12-01');

    final container = await start();

    expect(weights(container), [64]);
    expect(container.read(weightLogsProvider).error, null);
  });

  /// A server that takes every request and never answers.
  Future<SupabaseClient> silentServer() async {
    final silent = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    silent.listen((_) {});
    final quiet = SupabaseClient('http://localhost:${silent.port}', 'test-key');
    addTearDown(() => silent.close(force: true));
    addTearDown(quiet.dispose);
    return quiet;
  }

  test('gives up on a server that never answers', () async {
    client = await silentServer();
    storage = FakeStorage([log(63, 12, id: 'a')]);

    final container = await start();

    expect(weights(container), [63]);
    expect(
      container.read(weightLogsProvider).error,
      'Could not load your weights. Check your internet.',
    );
  });

  test('says to check first when saving gets no answer', () async {
    client = await silentServer();
    final container = await start();

    final isSaved = await container
        .read(weightLogsProvider.notifier)
        .addItem(log(61, 20));

    expect(isSaved, isFalse);
    expect(
      container.read(weightLogsProvider).error,
      'No answer. Pull down to check before trying again.',
    );
  });

  test('says when loading fails', () async {
    server.failures.add('GET weight_logs');

    final container = await start();

    expect(
      container.read(weightLogsProvider).error,
      'Could not load your weights. Check your internet.',
    );
  });
}
