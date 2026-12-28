import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/notifiers/exercises_notifier.dart';
import 'package:replog/notifiers/favorites_notifier.dart';
import 'package:replog/notifiers/workouts_notifier.dart';
import 'package:replog/screens/exercises/exercise_picker_screen.dart';
import 'package:replog/screens/workouts/workout_form_screen.dart';
import 'package:replog/widgets/exercise_entry_card.dart';

import '../helpers/fake_workouts_notifier.dart';
import '../helpers/test_app.dart' show loadTestFont;

const exercises = [
  Exercise(id: '1', name: 'Bench press', muscleGroup: 'chest'),
  Exercise(id: '2', name: 'Leg press', muscleGroup: 'legs'),
  Exercise(id: '3', name: 'Squat', muscleGroup: 'legs', equipment: 'Barbell'),
];

/// Starts with a ready-made state and counts the taps on Retry.
class FakeExercisesNotifier extends ExercisesNotifier {
  FakeExercisesNotifier(this.first);

  final ListState<Exercise> first;
  int loads = 0;

  @override
  ListState<Exercise> build() => first;

  @override
  Future<void> load() async => loads++;
}

/// Bench press is the only favourite.
class FakeFavoritesNotifier extends FavoritesNotifier {
  @override
  Set<String> build() => {'1'};

  @override
  Future<void> load() async {}
}

/// Opens the real workout form, then the real picker on top of it.
Future<(FakeExercisesNotifier, FakeWorkoutsNotifier)> pumpPicker(
  WidgetTester tester,
  ListState<Exercise> state, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final notifier = FakeExercisesNotifier(state);
  final workouts = FakeWorkoutsNotifier(const ListState());
  final router = GoRouter(
    initialLocation: '/workouts/form',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Text('Start'),
        routes: [
          GoRoute(
            path: 'workouts/form',
            builder: (_, _) => const WorkoutFormScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/exercises/picker',
        builder: (_, _) => const ExercisePickerScreen(),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        exercisesProvider.overrideWith(() => notifier),
        favoriteIdsProvider.overrideWith(FakeFavoritesNotifier.new),
        workoutsProvider.overrideWith(() => workouts),
      ],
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

  final addButton = find.text('Add exercise');
  await tester.ensureVisible(addButton);
  await tester.pumpAndSettle();
  await tester.tap(addButton);
  // Not pumpAndSettle: the loading circle never stops turning.
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(find.byType(ExercisePickerScreen), findsOneWidget);
  return (notifier, workouts);
}

void main() {
  setUpAll(loadTestFont);

  testWidgets('the chosen exercise is saved in the workout', (tester) async {
    final (_, workouts) = await pumpPicker(
      tester,
      const ListState(items: exercises),
    );
    await tester.ensureVisible(find.text('Squat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Squat'));
    await tester.pumpAndSettle();

    // Back in the workout form, with one exercise added.
    expect(find.byType(ExercisePickerScreen), findsNothing);
    expect(find.byType(ExerciseEntryCard), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), 'Leg day');
    await tester.tap(find.text('Save workout'));
    await tester.pumpAndSettle();

    final saved = workouts.added.single.exercises.single;
    expect(saved.exerciseId, '3');
    expect(saved.exerciseName, 'Squat');
    expect(saved.muscleGroup, 'legs');
  });

  testWidgets('going back adds nothing', (tester) async {
    await pumpPicker(tester, const ListState(items: exercises));
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byType(WorkoutFormScreen), findsOneWidget);
    expect(find.byType(ExerciseEntryCard), findsNothing);
  });

  testWidgets('search, muscles and favourites filter the list', (tester) async {
    await pumpPicker(tester, const ListState(items: exercises));
    expect(find.text('Legs, Barbell'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'press');
    await tester.pump();
    expect(find.text('Squat'), findsNothing);
    expect(find.text('Leg press'), findsOneWidget);

    await tester.tap(find.text('Favourites'));
    await tester.pump();
    expect(find.text('Leg press'), findsNothing);
    expect(find.text('Bench press'), findsOneWidget);

    await tester.ensureVisible(find.text('Back'));
    await tester.tap(find.text('Back'));
    await tester.pump();
    expect(find.text('No exercises found'), findsOneWidget);
  });

  testWidgets('shows loading, and an error with Retry', (tester) async {
    await pumpPicker(tester, const ListState(isLoading: true));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(const SizedBox()); // closes the first app
    final (notifier, _) = await pumpPicker(
      tester,
      const ListState(error: 'Offline'),
    );
    expect(find.text('Offline'), findsOneWidget);
    await tester.ensureVisible(find.text('Retry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry'));
    expect(notifier.loads, 1);
  });

  testWidgets('fits large text on a small phone', (tester) async {
    await pumpPicker(tester, const ListState(items: exercises), textScale: 2);
    expect(tester.takeException(), isNull);

    // The title stays above the search field.
    final titleBottom = tester.getBottomLeft(find.text('Choose an exercise'));
    final searchTop = tester.getTopLeft(find.byType(TextField).last);
    expect(titleBottom.dy, lessThanOrEqualTo(searchTop.dy));

    await tester.scrollUntilVisible(
      find.text('Squat'),
      100,
      scrollable: find
          .descendant(
            of: find.byType(ExercisePickerScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(tester.takeException(), isNull);
  });
}
