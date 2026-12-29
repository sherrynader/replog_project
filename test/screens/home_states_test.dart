import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/notifiers/activities_notifier.dart';
import 'package:replog/screens/home/home_screen.dart';
import 'package:replog/screens/home/progress_screen.dart';
import 'package:replog/screens/home/sample_data.dart';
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
    await tester.scrollUntilVisible(find.text('More detail'), 200);
    await tester.ensureVisible(find.text('More detail'));
    await tester.pump();
    await tester.tap(find.text('More detail'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Record a workout with weights to see these.'),
      200,
    );
    expect(tester.takeException(), null);
  });
}
