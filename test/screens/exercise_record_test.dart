import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/models/workout_exercise.dart';
import 'package:replog/notifiers/exercises_notifier.dart';
import 'package:replog/notifiers/favorites_notifier.dart';
import 'package:replog/notifiers/workouts_notifier.dart';
import 'package:replog/screens/exercises/exercise_details_screen.dart';
import 'package:replog/screens/exercises/exercise_record.dart';
import 'package:replog/screens/workouts/workout_form_screen.dart';

import '../helpers/test_app.dart' show loadTestFont;

const squat = Exercise(id: '1', name: 'Squat', muscleGroup: 'legs');

/// One workout with a set of the exercise for each weight.
Workout makeWorkout(int day, List<double> weights, {String id = '1'}) {
  return Workout(
    id: '$day',
    title: 'Leg day',
    workoutDate: DateTime(2026, 12, day),
    durationMin: 40,
    exercises: [
      for (final weight in weights)
        WorkoutExercise(
          exerciseId: id,
          exerciseName: 'Squat',
          muscleGroup: 'legs',
          sets: 3,
          reps: 10,
          weightKg: weight,
        ),
    ],
  );
}

/// Opens the details. The workout form is replaced by its suggested names.
Future<void> pumpDetails(
  WidgetTester tester,
  List<Workout> workouts, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            const ExerciseDetailsScreen(exercise: squat),
      ),
      GoRoute(
        path: '/workouts/form',
        builder: (context, state) {
          final suggested = (state.extra! as WorkoutFormArgs).suggested!;
          return Text('Form with ${suggested.single.exerciseName}');
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        exercisesProvider.overrideWithBuild((ref, _) => const ListState()),
        favoriteIdsProvider.overrideWithBuild((ref, _) => {}),
        workoutsProvider.overrideWithBuild(
          (ref, _) => ListState(items: workouts),
        ),
      ],
      child: MaterialApp.router(
        theme: ThemeData(fontFamily: 'TestFont'),
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(loadTestFont);

  test('finds the best weight, the workouts and the last date', () {
    final record = findRecord([
      makeWorkout(5, [40]),
      makeWorkout(20, [30, 35]), // twice in one workout counts once
      makeWorkout(25, [90], id: '2'), // another exercise
    ], '1');

    expect(record.bestKg, 40);
    expect(record.timesDone, 2);
    expect(record.lastDate, DateTime(2026, 12, 20));
  });

  test('an exercise that was never done has no date', () {
    final record = findRecord([], '1');
    expect(record.timesDone, 0);
    expect(record.lastDate, isNull);
  });

  testWidgets('the card shows the numbers', (tester) async {
    await pumpDetails(tester, [
      makeWorkout(5, [42.5]),
    ]);

    expect(find.text('42.5 kg'), findsOneWidget);
    expect(find.text('Workout'), findsOneWidget);
    expect(find.text('Last time: 5 Dec 2026'), findsOneWidget);
  });

  testWidgets('without a weight the card hides the best weight', (
    tester,
  ) async {
    await pumpDetails(tester, [
      makeWorkout(5, [0]),
    ]);
    expect(find.text('Best weight'), findsNothing);
    expect(find.text('Workout'), findsOneWidget);
  });

  testWidgets('says what to do when there is no record', (tester) async {
    await pumpDetails(tester, []);
    expect(find.textContaining('Do this exercise'), findsOneWidget);
  });

  testWidgets('the button opens the form with this exercise', (tester) async {
    await pumpDetails(tester, []);

    final button = find.text('Start a workout with this');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Form with Squat'), findsOneWidget);
  });

  testWidgets('fits large text on a small phone', (tester) async {
    await pumpDetails(tester, [
      makeWorkout(5, [9999.99]),
    ], textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
