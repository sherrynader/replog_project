import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/app.dart';
import 'package:replog/core/app_router.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/screens/home/home_theme.dart';

import '../helpers/sample_data.dart';

import '../helpers/logged_in.dart';

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  Future<void> pumpApp(WidgetTester tester, {bool hasData = false}) async {
    appRouter.go('/');
    await tester.pumpWidget(
      ProviderScope(
        // With data, the made-up user and their goal and level come along
        overrides: hasData
            ? [
                authProvider.overrideWithBuild((ref, notifier) => 'preview'),
                ...sampleOverrides(),
              ]
            : loggedIn,
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder tab(String label) => find.byTooltip(label);

  testWidgets('each bottom tab opens its screen', (tester) async {
    await pumpApp(tester);
    expect(find.text('workouts this week'), findsOneWidget);

    await tester.tap(tab('Workouts'));
    await tester.pumpAndSettle();
    expect(find.text('No workouts yet'), findsOneWidget);

    await tester.tap(tab('Exercises'));
    await tester.pumpAndSettle();
    expect(find.text('No exercises yet'), findsOneWidget);

    await tester.tap(tab('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly goals'), findsOneWidget);

    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Log out'), findsOneWidget);

    await tester.tap(tab('Home'));
    await tester.pumpAndSettle();
    expect(find.text('workouts this week'), findsOneWidget);
  });

  testWidgets('screen readers hear which tab is selected', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    await tester.tap(tab('Activity'));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.bySemanticsLabel('Activity').last),
      isSemantics(isSelected: true, isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Home').last),
      isSemantics(isSelected: false, isButton: true),
    );
    handle.dispose();
  });

  testWidgets('back goes to Home before leaving the app', (tester) async {
    await pumpApp(tester);
    await tester.tap(tab('Activity'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('workouts this week'), findsOneWidget);

    // On Home nothing holds the app back any more
    final scope = tester.widget<PopScope>(
      find.byWidgetPredicate((widget) => widget is PopScope).first,
    );
    expect(scope.canPop, isTrue);
  });

  testWidgets('Home opens progress and the weight sheet', (tester) async {
    await pumpApp(tester, hasData: true);

    await tester.scrollUntilVisible(find.text('See progress'), 200);
    await tester.tap(find.text('See progress'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('62.5 kg'), 200);
    await tester.scrollUntilVisible(find.text('Add weight'), 200);
    await tester.tap(find.text('Add weight'));
    await tester.pumpAndSettle();
    expect(find.text('New weight'), findsOneWidget);
  });

  testWidgets('Home opens the suggested workout', (tester) async {
    await pumpApp(tester, hasData: true);

    await tester.tap(find.text('Leg day'));
    await tester.pumpAndSettle();
    expect(find.text('Squat'), findsOneWidget);
    expect(find.text('2 sets of 8 reps, 31.5 kg'), findsOneWidget);
  });

  testWidgets('the bottom bar fits every open tab on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    appRouter.go('/');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...loggedIn,
          ...sampleOverrides(isEmpty: true, withUser: false),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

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

  testWidgets('without internet, Home still leads to the saved weights', (
    tester,
  ) async {
    appRouter.go('/');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWithBuild((ref, notifier) => 'preview'),
          // The workouts could not load, and the weights are on the phone
          ...sampleOverrides(
            workouts: const ListState(error: 'Check your internet.'),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Show saved weights'));
    await tester.pumpAndSettle();

    expect(find.textContaining('saved on this phone'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('62.5 kg'), 200);
    expect(find.text('Add weight'), findsNothing);
  });

  testWidgets('every route in the plan opens', (tester) async {
    await pumpApp(tester);
    const paths = [
      '/register',
      '/profile/edit',
      '/exercises/details',
      '/exercises/form',
      '/exercises/picker',
      '/workouts/details',
      '/workouts/form',
      '/activity/form',
      '/goals',
      '/goals/form',
      '/progress',
      '/suggestion',
    ];

    for (final path in paths) {
      appRouter.go(path);
      await tester.pumpAndSettle();
      expect(find.text('Page Not Found'), findsNothing, reason: path);
      expect(tester.takeException(), null, reason: path);
    }
  });
}
