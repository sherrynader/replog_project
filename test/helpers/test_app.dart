import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/models/workout_exercise.dart';
import 'package:replog/notifiers/workouts_notifier.dart';
import 'package:replog/screens/workouts/workout_details_screen.dart';
import 'package:replog/screens/workouts/workout_form_screen.dart';
import 'package:replog/screens/workouts/workout_history_screen.dart';

import 'fake_workouts_notifier.dart';

const squat = WorkoutExercise(
  exerciseId: 'e1',
  exerciseName: 'Squat',
  muscleGroup: 'legs',
  sets: 3,
  reps: 10,
  weightKg: 32.5,
);

Workout makeWorkout(String id, String title, DateTime date, {int min = 45}) {
  return Workout(
    id: id,
    title: title,
    workoutDate: date,
    durationMin: min,
    exercises: const [squat],
  );
}

/// Loads a real font from the Flutter SDK. The default test font draws every
/// letter as a wide square, which makes normal text overflow.
Future<void> loadTestFont() async {
  final sdk = Platform.environment['FLUTTER_ROOT'];
  final file = File(
    '$sdk/bin/cache/artifacts/material_fonts/RobotoCondensed-Bold.ttf',
  );
  final bytes = file.readAsBytesSync();
  final loader = FontLoader('TestFont');
  loader.addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

/// Opens the three workout screens on a phone of the given size.
Future<void> pumpApp(
  WidgetTester tester,
  FakeWorkoutsNotifier notifier, {
  Size size = const Size(360, 640),
  WorkoutFormArgs? formArgs,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const WorkoutHistoryScreen(),
      ),
      GoRoute(
        path: '/workouts/details',
        builder: (context, state) =>
            WorkoutDetailsScreen(workout: state.extra! as Workout),
      ),
      GoRoute(
        path: '/workouts/form',
        builder: (context, state) =>
            WorkoutFormScreen(args: state.extra as WorkoutFormArgs?),
      ),
      GoRoute(
        path: '/exercises/picker',
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              TextButton(
                onPressed: () => context.pop(
                  const Exercise(id: 'e9', name: 'Lunge', muscleGroup: 'legs'),
                ),
                child: const Text('Pick Lunge'),
              ),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Cancel picking'),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [workoutsProvider.overrideWith(() => notifier)],
      child: MaterialApp.router(
        // The sizes from the design, without downloading the fonts
        theme: ThemeData(
          fontFamily: 'TestFont',
          textTheme: const TextTheme(
            displaySmall: TextStyle(fontSize: 40, height: 1),
            titleLarge: TextStyle(fontSize: 24, height: 1),
            bodyLarge: TextStyle(fontSize: 16, height: 1.3),
            bodyMedium: TextStyle(fontSize: 14, height: 1.3),
            labelLarge: TextStyle(fontSize: 17, height: 1.3),
          ),
        ),
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();

  if (formArgs != null) {
    router.push('/workouts/form', extra: formArgs);
    await tester.pumpAndSettle();
  }
}
