import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/notifiers/activities_notifier.dart';
import 'package:replog/screens/home/home_screen.dart';
import 'package:replog/screens/home/progress_screen.dart';

import '../helpers/sample_data.dart';

import 'package:replog/screens/home/suggestion_screen.dart';

void main() {
  /// Opens [screen] on a small phone with the workouts in the given state.
  Future<void> pump(
    WidgetTester tester,
    Widget screen,
    ListState<Workout> state,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: sampleOverrides(workouts: state, isEmpty: true),
        child: MaterialApp(home: screen),
      ),
    );
    await tester.pump();
  }

  const screens = [HomeScreen(), ProgressScreen(), SuggestionScreen()];

  testWidgets('every screen shows loading', (tester) async {
    for (final screen in screens) {
      await pump(tester, screen, const ListState(isLoading: true));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    }
  });

  testWidgets('every screen shows an error with Retry', (tester) async {
    for (final screen in screens) {
      await pump(tester, screen, const ListState(error: 'No internet.'));
      expect(find.text('No internet.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    }
  });

  testWidgets('shows an error when only the activities fail', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...sampleOverrides(isEmpty: true, withActivities: false),
          activitiesProvider.overrideWithBuild(
            (ref, notifier) => const ListState(error: 'No activities.'),
          ),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    expect(find.text('No activities.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('a new user sees helpful empty cards', (tester) async {
    await pump(tester, const HomeScreen(), const ListState());
    expect(find.text('Set a goal'), findsOneWidget);
    expect(find.text('Chest day'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('No workouts yet'), 200);
    expect(tester.takeException(), null);

    await pump(tester, const ProgressScreen(), const ListState());
    // No weight yet, so nothing claims to be 0 kg
    expect(find.text('Add a weight to see your trend.'), findsOneWidget);
    expect(find.text('0 kg'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Record a workout with weights to see these.'),
      200,
    );
    expect(tester.takeException(), null);
  });

  const stalled = ListState<Workout>(isLoading: true);

  testWidgets('a stalled request does not hide the saved weights', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: sampleOverrides(workouts: stalled),
        child: const MaterialApp(home: ProgressScreen()),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));
    expect(find.textContaining('saved on this phone'), findsOneWidget);

    // Trying again waits again, then gives the weights back
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    expect(find.textContaining('saved on this phone'), findsOneWidget);
  });

  testWidgets('a stalled Home offers Retry and the saved weights', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: sampleOverrides(workouts: stalled),
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump(const Duration(seconds: 10));

    expect(
      find.text('This is taking too long. Check your internet.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Show saved weights'), findsOneWidget);
  });
}
