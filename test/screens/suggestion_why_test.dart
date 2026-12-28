import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/core/suggestion_rules.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/screens/home/sample_data.dart';
import 'package:replog/screens/home/suggestion_screen.dart';

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  Future<void> pump(
    WidgetTester tester, {
    ListState<Workout>? workouts,
    Size size = const Size(360, 800),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (workouts != null)
            sampleWorkoutsProvider.overrideWithValue(workouts),
        ],
        child: const MaterialApp(home: HomeTheme(child: SuggestionScreen())),
      ),
    );
  }

  test('words the reason for each case', () {
    expect(suggestionReason('chest', 0, isNewUser: true), 'Start with chest');
    expect(
      suggestionReason('legs', 0, isNewUser: false),
      'No leg sets in the last 7 days',
    );
    expect(
      suggestionReason('arms', 1, isNewUser: false),
      'Only 1 arm set in the last 7 days',
    );
    expect(
      suggestionReason('shoulders', 3, isNewUser: false),
      'Only 3 shoulder sets in the last 7 days',
    );
  });

  testWidgets('shows all six muscles and why legs was chosen', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    expect(find.text('No leg sets in the last 7 days'), findsOneWidget);
    expect(find.bySemanticsLabel('Legs, 0 sets, suggested'), findsOneWidget);
    expect(find.bySemanticsLabel('Chest, 3 sets'), findsOneWidget);
    for (final name in [
      'Chest',
      'Back',
      'Legs',
      'Shoulders',
      'Arms',
      'Core',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    handle.dispose();
  });

  testWidgets('tells a new user where to start', (tester) async {
    await pump(tester, workouts: const ListState());

    expect(find.text('Start with chest'), findsOneWidget);
  });

  testWidgets('fits a narrow phone with large text', (tester) async {
    await pump(tester, size: const Size(320, 640), textScale: 1.3);

    await tester.scrollUntilVisible(find.text('Core'), 100);
    expect(tester.takeException(), null);
    await tester.scrollUntilVisible(find.text('Squat'), 100);
    expect(tester.takeException(), null);
  });
}
