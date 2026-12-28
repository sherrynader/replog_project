import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/app.dart';
import 'package:replog/core/app_router.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/screens/home/sample_data.dart';
import 'package:replog/widgets/week_strip.dart';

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
          currentUserIdProvider.overrideWithValue(null),
          if (isEmpty) ...[
            sampleWorkoutsProvider.overrideWithValue(const ListState()),
            sampleActivitiesProvider.overrideWithValue(const []),
            sampleWaterProvider.overrideWithValue(const []),
            sampleGoalProvider.overrideWithValue(null),
          ],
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
    'Set a goal': 'New goal',
    'Add water': 'Weekly goals',
    'Log a walk': 'New activity',
    'Record your first workout': 'Workout form: Member 3',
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

  testWidgets('the bottom bar fits every open tab on a small phone', (
    tester,
  ) async {
    await pump(tester, size: const Size(320, 640), textScale: 1.3);

    for (final name in [
      'Workouts',
      'Exercises',
      'Activity',
      'Profile',
      'Home',
    ]) {
      await tester.tap(find.byTooltip(name));
      await tester.pumpAndSettle();
      expect(tester.takeException(), null, reason: name);
    }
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
