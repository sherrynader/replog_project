import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/models/weight_log.dart';
import 'package:replog/notifiers/weight_notifier.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer.test());

  WeightNotifier notifier() => container.read(weightLogsProvider.notifier);
  List<WeightLog> items() => container.read(weightLogsProvider).items;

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

  test('adds in date order, newest first', () async {
    final isAdded = await notifier().addItem(
      WeightLog(weightKg: 61, logDate: DateTime(2026, 12, 20)),
    );

    expect(isAdded, isTrue);
    expect(items().map((log) => log.weightKg), [62.5, 61, 63, 64]);
    expect(items()[1].id, isNotNull);
  });

  test('refuses a wrong weight and keeps the list', () async {
    final isAdded = await notifier().addItem(
      WeightLog(weightKg: 10, logDate: DateTime(2026, 12, 20)),
    );

    expect(isAdded, isFalse);
    expect(items().length, 3);
    expect(container.read(weightLogsProvider).error, contains('30 to 300'));
  });

  test('keeps one entry per day', () async {
    await notifier().addItem(
      WeightLog(weightKg: 61, logDate: DateTime(2026, 12, 26, 20)),
    );
    expect(items().length, 3);
    expect(items().first.id, '3'); // the same entry, changed
    expect(items().first.weightKg, 61);

    // Moving the 1 Dec entry onto 12 Dec replaces that day
    await notifier().editItem(
      WeightLog(id: '1', weightKg: 64, logDate: DateTime(2026, 12, 12)),
    );
    expect(items().map((log) => log.id), ['3', '1']);
  });

  test('edits and deletes an entry', () async {
    await notifier().editItem(
      WeightLog(id: '1', weightKg: 65, logDate: DateTime(2026, 12, 27)),
    );
    expect(items().first.weightKg, 65);
    expect(items().length, 3);

    await notifier().deleteItem('1');
    expect(items().map((log) => log.id), ['3', '2']);
  });
}
