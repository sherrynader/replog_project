import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/notifiers/exercises_notifier.dart';
import 'package:replog/notifiers/favorites_notifier.dart';
import 'package:replog/notifiers/workouts_notifier.dart';
import 'package:replog/screens/exercises/exercise_details_screen.dart';
import 'package:replog/screens/exercises/exercise_info_card.dart';
import 'package:replog/screens/exercises/exercise_list_screen.dart';
import 'package:replog/screens/exercises/exercise_step_card.dart';

import '../helpers/test_app.dart' show loadTestFont;

const exercises = [
  Exercise(id: '1', name: 'Bench press', muscleGroup: 'chest'),
  Exercise(id: '2', name: 'Leg press', muscleGroup: 'legs'),
  Exercise(
    id: '3',
    name: 'Squat',
    muscleGroup: 'legs',
    equipment: 'Barbell',
    instructions: 'Bend your knees. Stand up again.',
  ),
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

/// No hearts, and nothing is loaded.
class FakeFavoritesNotifier extends FavoritesNotifier {
  @override
  Set<String> build() => {};
}

/// Opens the exercise list on a small phone.
Future<FakeExercisesNotifier> pumpList(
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
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const ExerciseListScreen(),
      ),
      GoRoute(
        path: '/exercises/details',
        builder: (context, state) =>
            ExerciseDetailsScreen(exercise: state.extra! as Exercise),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        exercisesProvider.overrideWith(() => notifier),
        workoutsProvider.overrideWithBuild((ref, _) => const ListState()),
        favoriteIdsProvider.overrideWith(FakeFavoritesNotifier.new),
      ],
      child: MaterialApp.router(
        // The sizes from the design, without downloading the fonts
        theme: ThemeData(
          fontFamily: 'TestFont',
          textTheme: const TextTheme(
            displaySmall: TextStyle(fontSize: 40),
            titleLarge: TextStyle(fontSize: 24),
            bodyLarge: TextStyle(fontSize: 16),
            bodyMedium: TextStyle(fontSize: 14),
            labelLarge: TextStyle(fontSize: 17),
          ),
        ),
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
  return notifier;
}

void main() {
  setUpAll(loadTestFont);

  testWidgets('shows every exercise and how many there are', (tester) async {
    await pumpList(tester, const ListState(items: exercises));
    expect(find.text('3 exercises'), findsOneWidget);
    expect(find.text('Bench press'), findsOneWidget);
    expect(find.text('Leg press'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
  });

  testWidgets('search and the muscle filter work together', (tester) async {
    await pumpList(tester, const ListState(items: exercises));

    await tester.enterText(find.byType(TextField), 'press');
    await tester.pump();
    expect(find.text('Squat'), findsNothing);
    expect(find.text('Bench press'), findsOneWidget);

    // The first Legs is the pill, the others are on the tiles.
    await tester.tap(find.text('Legs').first);
    await tester.pump();
    expect(find.text('Leg press'), findsOneWidget);
    expect(find.text('Bench press'), findsNothing);

    await tester.enterText(find.byType(TextField), 'plank');
    await tester.pump();
    expect(find.text('No exercises found'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(find.text('Bench press'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
  });

  testWidgets('shows loading, empty and error', (tester) async {
    await pumpList(tester, const ListState(isLoading: true));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(const SizedBox()); // closes the first app
    await pumpList(tester, const ListState());
    expect(find.text('No exercises yet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    final notifier = await pumpList(tester, const ListState(error: 'Offline'));
    expect(find.text('Offline'), findsOneWidget);
    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    expect(notifier.loads, 1);
  });

  testWidgets('a tile opens the details, and back returns', (tester) async {
    await pumpList(tester, const ListState(items: exercises));
    await tester.ensureVisible(find.text('Squat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Squat'));
    await tester.pumpAndSettle();

    expect(find.text('Barbell'), findsOneWidget);
    expect(find.text('Bend your knees.'), findsOneWidget);
    expect(find.text('Stand up again.'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('3 exercises'), findsOneWidget);
  });

  testWidgets('fits with large text and an open keyboard', (tester) async {
    await pumpList(tester, const ListState(items: exercises), textScale: 2);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Squat'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Squat'));
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseDetailsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the details fit a long name on a small phone', (tester) async {
    const longName = Exercise(
      id: '4',
      name: 'Single arm incline dumbbell bench press', // 40 characters
      muscleGroup: 'chest',
    );
    for (final textScale in [1.0, 2.0]) {
      await tester.pumpWidget(const SizedBox());
      await pumpList(
        tester,
        const ListState(items: [longName]),
        textScale: textScale,
      );
      await tester.ensureVisible(find.text(longName.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text(longName.name));
      await tester.pumpAndSettle();
      expect(find.text('No instructions added.'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // The whole name stays above the cards.
      final nameBottom = tester.getBottomLeft(find.text(longName.name)).dy;
      final cardsTop = tester.getTopLeft(find.byType(ExerciseInfoCard).first);
      expect(nameBottom, lessThanOrEqualTo(cardsTop.dy));
      final nameTop = tester.getTopLeft(find.text(longName.name)).dy;
      final backBottom = tester.getBottomLeft(find.byTooltip('Back')).dy;
      expect(nameTop, greaterThanOrEqualTo(backBottom));
    }
  });

  test('instructions become one step for each sentence', () {
    expect(splitIntoSteps('Lift 2.5 kg. Hold!  Lower it.\nRest'), [
      'Lift 2.5 kg.',
      'Hold!',
      'Lower it.',
      'Rest',
    ]);
    expect(splitIntoSteps(' '), isEmpty);
  });
}
