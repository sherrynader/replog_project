import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/app_dates.dart';
import 'package:replog/core/list_state.dart';

import '../helpers/fake_workouts_notifier.dart';
import '../helpers/test_app.dart';

void main() {
  setUpAll(loadTestFont);

  final today = DateTime.now();
  DateTime daysBefore(DateTime date, int days) {
    return DateTime(date.year, date.month, date.day - days);
  }

  final saturday = startOfWeek(today);
  final workouts = [
    makeWorkout('1', 'Push day', today, min: 45),
    makeWorkout('2', 'Pull day', saturday, min: 50),
    makeWorkout('3', 'Core', daysBefore(saturday, 1), min: 20),
    makeWorkout('4', 'Old one', daysBefore(saturday, 8), min: 30),
  ];

  testWidgets('groups by week and adds up only this week', (tester) async {
    await pumpApp(
      tester,
      FakeWorkoutsNotifier(ListState(items: workouts)),
      size: const Size(390, 1000),
    );

    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Last week'), findsOneWidget);
    final oldWeek = formatDate(daysBefore(saturday, 14));
    expect(find.text('Week of $oldWeek'), findsOneWidget);

    expect(find.text('2'), findsOneWidget); // workouts this week
    expect(find.text('95'), findsOneWidget); // minutes this week
    expect(find.text('45 min, 1 exercise'), findsOneWidget);
  });

  testWidgets('shows a loading indicator', (tester) async {
    await pumpApp(
      tester,
      FakeWorkoutsNotifier(const ListState(isLoading: true)),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('keeps the list visible while loading again', (tester) async {
    await pumpApp(
      tester,
      FakeWorkoutsNotifier(ListState(items: workouts, isLoading: true)),
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Push day'), findsOneWidget);
  });

  testWidgets('shows a message when there are no workouts', (tester) async {
    await pumpApp(tester, FakeWorkoutsNotifier(const ListState()));
    expect(find.text('No workouts yet'), findsOneWidget);
  });

  testWidgets('shows the error, and Retry loads again', (tester) async {
    final notifier = FakeWorkoutsNotifier(const ListState(error: 'No net'));
    await pumpApp(tester, notifier);
    expect(find.text('No net'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(notifier.loadCount, 1);
    expect(find.text('No net'), findsNothing);
  });

  testWidgets('a failed refresh keeps the list and offers Retry', (
    tester,
  ) async {
    final notifier = FakeWorkoutsNotifier(
      ListState(items: workouts, error: 'No net'),
    );
    await pumpApp(tester, notifier);
    expect(find.text('No net'), findsOneWidget);
    expect(find.text('Push day'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(notifier.loadCount, 1);
    expect(find.text('No net'), findsNothing);
  });

  testWidgets('opens the details and the empty form', (tester) async {
    await pumpApp(tester, FakeWorkoutsNotifier(ListState(items: workouts)));

    await tester.tap(find.text('Push day'));
    await tester.pumpAndSettle();
    expect(find.text('Workout details'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('New workout'));
    await tester.pumpAndSettle();
    expect(find.text('Save workout'), findsOneWidget);
  });

  for (final size in [const Size(320, 568), const Size(430, 932)]) {
    testWidgets('fits a $size phone with large text', (tester) async {
      await pumpApp(
        tester,
        FakeWorkoutsNotifier(ListState(items: workouts)),
        size: size,
        textScale: 1.3,
      );
      expect(tester.takeException(), null);
    });
  }
}
