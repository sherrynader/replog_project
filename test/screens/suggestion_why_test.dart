import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/core/suggestion_rules.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/models/workout_exercise.dart';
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
    expect(
      suggestionReason('legs', 10, isNewUser: false),
      'All muscles hit 10 sets. Legs has the fewest',
    );
  });

  testWidgets('shows all six muscles and why legs was chosen', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    expect(find.text('No leg sets in the last 7 days'), findsOneWidget);
    expect(find.bySemanticsLabel('Legs, 0 of 10 sets, suggested'), findsOneWidget);
    expect(find.bySemanticsLabel('Chest, 3 of 10 sets'), findsOneWidget);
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

  testWidgets('fills the bars towards 10 and ticks a reached target', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    const setsByMuscle = {'chest': 3, 'back': 10, 'shoulders': 12};
    await pump(
      tester,
      workouts: ListState(
        items: [
          Workout(
            title: 'Test',
            workoutDate: DateTime.now(),
            durationMin: 30,
            exercises: [
              for (final entry in setsByMuscle.entries)
                WorkoutExercise(
                  exerciseName: entry.key,
                  muscleGroup: entry.key,
                  sets: entry.value,
                  reps: 10,
                  weightKg: 0,
                ),
            ],
          ),
        ],
      ),
    );

    final bars = tester
        .widgetList<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        )
        .map((bar) => bar.value)
        .toList();
    // chest, back, legs, shoulders, arms, core
    expect(bars, [0.3, 1.0, 0.0, 1.0, 0.0, 0.0]);
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));
    expect(find.text('3/10'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Shoulders, 12 of 10 sets, target reached'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('explains the weight on each card', (tester) async {
    WorkoutExercise done(String id, {int reps = 10, double kg = 30}) {
      return WorkoutExercise(
        exerciseId: id,
        exerciseName: id,
        muscleGroup: 'legs',
        sets: 3,
        reps: reps,
        weightKg: kg,
      );
    }

    // Old enough that legs is still not trained in the last 7 days.
    // legs-1 reached the target, legs-2 fell short, legs-3 had no weight and
    // legs-4 was never done. Other muscles are trained today.
    await pump(
      tester,
      size: const Size(360, 1600),
      workouts: ListState(
        items: [
          Workout(
            title: 'Today',
            workoutDate: DateTime.now(),
            durationMin: 30,
            exercises: [
              for (final muscle in muscleGroups)
                if (muscle != 'legs')
                  WorkoutExercise(
                    exerciseName: muscle,
                    muscleGroup: muscle,
                    sets: 3,
                    reps: 10,
                    weightKg: 0,
                  ),
            ],
          ),
          Workout(
            title: 'Old legs',
            workoutDate: DateTime.now().subtract(const Duration(days: 30)),
            durationMin: 30,
            exercises: [
              done('legs-1'),
              done('legs-2', reps: 6),
              done('legs-3', kg: 0),
            ],
          ),
        ],
      ),
    );

    expect(find.text('2 sets of 10 reps, 32.5 kg'), findsOneWidget);
    expect(find.text('2.5 kg since last time'), findsOneWidget);
    expect(find.text('2 sets of 10 reps, 30 kg'), findsOneWidget);
    expect(find.text('Same as last time'), findsOneWidget);
    expect(find.text('2 sets of 10 reps, 0 kg'), findsOneWidget);
    expect(find.text('No added weight'), findsOneWidget);
    expect(find.text('2 sets of 10 reps'), findsOneWidget);
    expect(find.text('New: pick a weight you can control'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_upward_rounded), findsOneWidget);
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
