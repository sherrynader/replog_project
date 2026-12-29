import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/app.dart';
import 'package:replog/core/app_router.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/screens/home/progress_screen.dart';
import 'package:replog/screens/home/sample_data.dart';
import 'package:replog/widgets/home_top.dart';
import 'package:replog/widgets/suggestion_card.dart';
import 'package:replog/widgets/week_bar_chart.dart';
import 'package:replog/widgets/week_strip.dart';
import 'package:replog/widgets/workout_card.dart';

import '../helpers/logged_in.dart';

const actions = [
  'Set a goal',
  'Add water',
  'Log a walk',
  'Record your first workout',
];

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  Future<void> pump(
    WidgetTester tester, {
    bool isEmpty = true,
    Size size = const Size(360, 800),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    appRouter.go('/');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...loggedIn,
          ...sampleOverrides(isEmpty: isEmpty, withUser: false),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapAction(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  const destinations = {
    'Set a goal': 'Save goal',
    'Add water': 'Weekly goals',
    'Log a walk': 'New activity',
    'Record your first workout': 'New workout',
  };

  for (final entry in destinations.entries) {
    testWidgets('"${entry.key}" opens the right place', (tester) async {
      await pump(tester);
      await tapAction(tester, entry.key);

      expect(find.text(entry.value), findsOneWidget);
    });
  }

  testWidgets('the active card names the week it measures', (tester) async {
    await pump(tester, isEmpty: false);
    expect(find.textContaining('of 200 min this week'), findsOneWidget);

    await tester.pumpWidget(const SizedBox()); // start a fresh app
    await pump(tester);
    expect(find.textContaining('min this week'), findsNothing);
  });

  testWidgets('the water bar says what it fills towards', (tester) async {
    await pump(tester, isEmpty: false);

    expect(find.text('of 2000 ml today'), findsOneWidget);
  });

  testWidgets('the week strip does not cover the streak', (tester) async {
    await pump(tester, isEmpty: false, size: const Size(320, 640));

    final streak = find.textContaining('weeks in a row');
    expect(streak, findsOneWidget);
    expect(
      tester.getBottomLeft(streak).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(WeekStrip)).dy),
    );
    expect(tester.takeException(), null);
  });

  testWidgets('a user with data sees none of the actions', (tester) async {
    await pump(tester, isEmpty: false);

    for (final label in actions) {
      expect(find.text(label), findsNothing);
    }
  });

  testWidgets('both suggestions open their own workout', (tester) async {
    await pump(tester, isEmpty: false);
    final titles = tester
        .widgetList<SuggestionCard>(find.byType(SuggestionCard))
        .map((card) => card.title)
        .toList();
    expect(titles.toSet(), hasLength(2));

    await tapAction(tester, titles.last);
    expect(find.text('Suggested workout'), findsOneWidget);
    expect(find.text(titles.last), findsOneWidget);
  });

  // The letters of the test font are very wide, so these pages need more room
  const wide = Size(600, 1000);

  testWidgets('shows the last three workouts, and one opens its page', (
    tester,
  ) async {
    await pump(tester, isEmpty: false, size: wide);

    for (final title in ['Push day', 'Back and arms', 'Core session']) {
      expect(find.text(title), findsOneWidget);
    }
    expect(find.byType(WorkoutCard), findsNWidgets(3));

    await tapAction(tester, 'Push day');
    expect(find.text('Workout details'), findsOneWidget);
  });

  testWidgets('See all opens the Workouts tab', (tester) async {
    await pump(tester, isEmpty: false, size: wide);
    await tapAction(tester, 'See all');

    expect(find.byType(HomeTop), findsNothing);
    expect(find.text('Workouts'), findsWidgets);
  });

  testWidgets('the chart is on Home, and See progress opens the page', (
    tester,
  ) async {
    await pump(tester, isEmpty: false);
    expect(find.byType(WeekBarChart), findsOneWidget);

    await tapAction(tester, 'See progress');
    expect(find.byType(ProgressScreen), findsOneWidget);
  });

  testWidgets('fits a narrow phone with large text', (tester) async {
    await pump(tester, size: const Size(320, 640), textScale: 1.3);

    for (final label in actions) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), null);
  });
}
