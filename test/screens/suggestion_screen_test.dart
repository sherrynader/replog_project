import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/models/exercise.dart' show Exercise;
import 'package:replog/notifiers/exercises_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/core/suggestion_rules.dart';
import 'package:replog/models/activity.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/models/workout_exercise.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/screens/home/sample_data.dart';
import 'package:replog/screens/home/suggestion_screen.dart';
import 'package:replog/widgets/muscle_tile.dart';

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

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
        overrides: sampleOverrides(workouts: workouts),
        child: const MaterialApp(home: HomeTheme(child: SuggestionScreen())),
      ),
    );
  }

  testWidgets('shows all six muscles and why legs was chosen', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    expect(
      find.text('Time for legs: last trained 16 days ago'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Legs, 0 of 10 sets, suggested'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Chest, 3 of 10 sets'), findsOneWidget);
    for (final name in ['Chest', 'Back', 'Legs', 'Shoulders', 'Arms', 'Core']) {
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
    // legs-1 reached the target and legs-2 fell short, so both stay. legs-3
    // had no weight and has waited longer. legs-4 was never done.
    // Other muscles are trained today.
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
            exercises: [done('legs-1'), done('legs-2', reps: 6)],
          ),
          Workout(
            title: 'Older legs',
            workoutDate: DateTime.now().subtract(const Duration(days: 40)),
            durationMin: 30,
            exercises: [done('legs-3', kg: 0), done('legs-5')],
          ),
        ],
      ),
    );

    // Squat reached 10 reps, so it gets about 5% more and starts at 8 again
    expect(find.text('2 sets of 8 reps, 31.5 kg'), findsOneWidget);
    expect(find.text('1.5 kg since last time'), findsOneWidget);
    // The lunge did 6 reps, so it keeps the weight and aims for 8
    expect(find.text('2 sets of 8 reps, 30 kg'), findsOneWidget);
    expect(find.text('Same weight, more reps'), findsOneWidget);
    // The leg press had no weight, so only its reps go up
    expect(find.text('2 sets of 11 reps'), findsOneWidget);
    expect(find.text('More reps than last time'), findsOneWidget);
    // The leg curl was never done
    expect(find.text('2 sets of 8 reps'), findsOneWidget);
    expect(find.text('New: pick a weight you can control'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_upward_rounded), findsOneWidget);
  });

  testWidgets('holds a plank instead of counting reps', (tester) async {
    await pump(tester, size: const Size(360, 1600));

    await tester.tap(find.text('Core'));
    await tester.pumpAndSettle();

    expect(find.text('2 holds, as long as your form is good'), findsOneWidget);
  });

  testWidgets('Home hides machine exercises, and is remembered', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget app() => ProviderScope(
      key: UniqueKey(),
      overrides: [
        ...sampleOverrides(withExercises: false),
        exercisesProvider.overrideWithBuild(
          (ref, notifier) => const ListState(
            items: [
              Exercise(
                id: 'a',
                name: 'Leg press',
                muscleGroup: 'legs',
                equipment: 'Leg press machine',
              ),
              Exercise(
                id: 'b',
                name: 'Walking lunge',
                muscleGroup: 'legs',
                equipment: 'Bodyweight',
              ),
            ],
          ),
        ),
      ],
      child: const MaterialApp(home: HomeTheme(child: SuggestionScreen())),
    );
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Leg press'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Leg press'), findsNothing);
    expect(find.text('Walking lunge'), findsOneWidget);
    expect(
      find.text(
        'Only 1 leg exercise fits your equipment. Add your own in Exercises.',
      ),
      findsOneWidget,
    );

    // Adding the machine brings its exercise back
    await tester.tap(find.text('My equipment: Dumbbells'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Other machines'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(
      find.text('My equipment: Dumbbells, Other machines'),
      findsOneWidget,
    );
    expect(find.text('Leg press'), findsOneWidget);

    // The equipment of the gym is another list
    await tester.tap(find.text('Gym'));
    await tester.pumpAndSettle();
    expect(find.text('My equipment: all'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    // A fresh start of the app still has Home and its equipment chosen
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Walking lunge'), findsOneWidget);
    expect(find.text('Leg press'), findsOneWidget);
  });

  testWidgets('a run today moves the suggestion off legs', (tester) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: sampleOverrides(
          activities: [
            Activity(
              type: ActivityType.run,
              durationMin: 30,
              activityDate: DateTime.now(),
            ),
          ],
        ),
        child: const MaterialApp(home: HomeTheme(child: SuggestionScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Leg day'), findsNothing);
    expect(find.textContaining('Legs wait after your run'), findsOneWidget);
  });

  testWidgets('shows the exercises before the muscle grid', (tester) async {
    await pump(tester, size: const Size(375, 812));
    await tester.pumpAndSettle();

    // The first exercise is on screen without scrolling
    expect(find.text('Squat'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Squat')).dy, lessThan(600));
  });

  testWidgets('tapping a muscle shows its workout, and back', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, size: const Size(360, 1200));

    await tester.ensureVisible(find.text('Chest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chest'));
    await tester.pumpAndSettle();
    expect(find.text('Chest day'), findsOneWidget);
    expect(
      find.text('Your choice: 3 chest sets in the last 7 days'),
      findsOneWidget,
    );
    expect(find.text('Bench press'), findsOneWidget);
    expect(find.text('Squat'), findsNothing);
    // The tag stays on the muscle we recommended
    expect(find.text('Suggested'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Chest, 3 of 10 sets')),
      isSemantics(isSelected: true, isButton: true, hasTapAction: true),
    );

    await tester.ensureVisible(find.text('Legs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Legs'));
    await tester.pumpAndSettle();
    expect(find.text('Leg day'), findsOneWidget);
    expect(
      find.text('Time for legs: last trained 16 days ago'),
      findsOneWidget,
    );
    expect(find.text('Squat'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('swaps an exercise for another of the muscle', (tester) async {
    await pump(tester, size: const Size(360, 1600));
    expect(find.text('Squat'), findsOneWidget);
    expect(find.text('Calf raise'), findsNothing);

    await tester.tap(find.text('Swap').first);
    await tester.pumpAndSettle();

    expect(find.text('Squat'), findsNothing);
    expect(find.text('Calf raise'), findsOneWidget);
  });

  testWidgets('every muscle tile is big enough to tap', (tester) async {
    await pump(tester);

    for (final tile in find.byType(MuscleTile).evaluate()) {
      expect(tile.size!.height, greaterThanOrEqualTo(48));
      expect(tile.size!.width, greaterThanOrEqualTo(48));
    }
    expect(find.byType(MuscleTile), findsNWidgets(6));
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
