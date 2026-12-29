import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/models/weight_log.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/weight_notifier.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/fake_activity_server.dart';

class TestWeightNotifier extends WeightNotifier {
  TestWeightNotifier(this.client);

  final SupabaseClient client;

  @override
  SupabaseClient get supabase => client;
}

void main() {
  late FakeActivityServer server;
  late SupabaseClient client;

  setUp(() async {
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
        weightLogsProvider.overrideWith(() => TestWeightNotifier(client)),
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

  test('says when loading fails', () async {
    server.failures.add('GET weight_logs');

    final container = await start();

    expect(
      container.read(weightLogsProvider).error,
      'Could not load your weights. Check your internet.',
    );
  });
}
