import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/app_dates.dart';
import 'package:replog/core/list_state.dart';

import '../helpers/fake_workouts_notifier.dart';
import '../helpers/test_app.dart';

void main() {
  setUpAll(loadTestFont);

  final today = DateTime.now();

  Future<FakeWorkoutsNotifier> openDetails(
    WidgetTester tester, {
    double textScale = 1,
  }) async {
    final notifier = FakeWorkoutsNotifier(
      ListState(items: [makeWorkout('1', 'Leg day', today)]),
    );
    await pumpApp(tester, notifier, textScale: textScale);
    await tester.tap(find.text('Leg day'));
    await tester.pumpAndSettle();
    return notifier;
  }

  Future<void> tapDelete(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Delete workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete workout'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the workout and its exercises', (tester) async {
    await openDetails(tester);

    expect(find.text('Leg day'), findsOneWidget);
    expect(find.text(formatDate(today)), findsOneWidget);
    expect(find.text('45 min'), findsOneWidget);
    expect(find.text('exercise'), findsOneWidget);
    expect(find.text('975'), findsOneWidget); // 3 x 10 x 32.5 kg lifted
    expect(find.text('No notes for this workout.'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
    expect(find.text('Legs, barbell'), findsOneWidget);
    expect(find.text('32.5'), findsOneWidget);
  });

  testWidgets('cancelling keeps the workout', (tester) async {
    final notifier = await openDetails(tester);
    await tapDelete(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(notifier.state.items.length, 1);
    expect(find.text('Workout details'), findsOneWidget);
  });

  testWidgets('confirming deletes it and returns to history', (tester) async {
    await openDetails(tester);
    await tapDelete(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('No workouts yet'), findsOneWidget);
  });

  testWidgets('a failed delete stays here with a message', (tester) async {
    final notifier = await openDetails(tester);
    notifier.shouldFail = true;
    await tapDelete(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Fake failure'), findsOneWidget);
    expect(find.text('Workout details'), findsOneWidget);
  });

  testWidgets('shows the new values after an edit', (tester) async {
    final notifier = await openDetails(tester);
    await tester.tap(find.text('Edit workout'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Leg day'), 'X');
    await tester.tap(find.text('Save workout'));
    await tester.pumpAndSettle();

    expect(find.text('Workout details'), findsOneWidget);
    expect(find.text('X'), findsOneWidget);
    expect(notifier.edited.single.id, '1');
  });

  testWidgets('has no overflow with large text', (tester) async {
    await openDetails(tester, textScale: 1.3);
    expect(tester.takeException(), null);
  });
}
