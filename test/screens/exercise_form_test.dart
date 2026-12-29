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
import 'package:replog/screens/exercises/exercise_form_screen.dart';
import 'package:replog/screens/exercises/exercise_list_screen.dart';

import '../helpers/test_app.dart' show loadTestFont;

const starter = Exercise(id: '1', name: 'Squat', muscleGroup: 'legs');
const mine = Exercise(id: '2', userId: 'u1', name: 'Row', muscleGroup: 'back');

/// Saves in memory. When [works] is false, every change fails.
class FakeExercisesNotifier extends ExercisesNotifier {
  bool works = true;

  @override
  ListState<Exercise> build() => const ListState(items: [mine, starter]);

  @override
  Future<bool> addItem(Exercise exercise) async {
    if (works) {
      final saved = Exercise(
        id: 'new',
        userId: 'u1',
        name: exercise.name,
        muscleGroup: exercise.muscleGroup,
      );
      state = ListState(items: [...state.items, saved]);
    }
    return works;
  }

  @override
  Future<bool> editItem(Exercise exercise) async {
    if (works) {
      state = ListState(
        items: [
          for (final item in state.items)
            item.id == exercise.id ? exercise : item,
        ],
      );
    }
    return works;
  }

  @override
  Future<bool> deleteItem(String id) async {
    if (works) {
      state = ListState(
        items: [
          for (final item in state.items)
            if (item.id != id) item,
        ],
      );
    }
    return works;
  }
}

class FakeFavoritesNotifier extends FavoritesNotifier {
  bool works = true;

  @override
  Set<String> build() => {};

  @override
  Future<bool> toggle(String exerciseId) async {
    if (!works) return false;
    state = state.contains(exerciseId)
        ? state.difference({exerciseId})
        : {...state, exerciseId};
    return true;
  }
}

late FakeExercisesNotifier exercises;
late FakeFavoritesNotifier favorites;

Future<void> pumpApp(WidgetTester tester, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  exercises = FakeExercisesNotifier();
  favorites = FakeFavoritesNotifier();
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const ExerciseListScreen()),
      GoRoute(
        path: '/exercises/details',
        builder: (_, state) =>
            ExerciseDetailsScreen(exercise: state.extra! as Exercise),
      ),
      GoRoute(
        path: '/exercises/form',
        builder: (_, state) =>
            ExerciseFormScreen(exercise: state.extra as Exercise?),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        exercisesProvider.overrideWith(() => exercises),
        workoutsProvider.overrideWithBuild((ref, _) => const ListState()),
        favoriteIdsProvider.overrideWith(() => favorites),
      ],
      child: MaterialApp.router(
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
}

/// Scrolls to a widget, taps it and waits for the animations.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

final nameField = find.byType(TextFormField).first;
final saveButton = find.widgetWithText(FilledButton, 'Add exercise');

void main() {
  setUpAll(loadTestFont);

  testWidgets('the form checks the name and the muscle group', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.byTooltip('Add exercise'));

    await tapOn(tester, saveButton);
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Choose a muscle group.'), findsOneWidget);

    await tester.enterText(nameField, 'a' * 41);
    await tapOn(tester, saveButton);
    expect(find.text('Use 40 characters or fewer.'), findsOneWidget);

    // Correcting the name removes its error.
    await tester.enterText(nameField, 'Plank');
    await tester.pump();
    expect(find.text('Use 40 characters or fewer.'), findsNothing);
    expect(find.byType(ExerciseFormScreen), findsOneWidget);
  });

  testWidgets('a new exercise appears in the list', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.byTooltip('Add exercise'));
    await tester.enterText(nameField, '  Plank ');
    await tapOn(tester, find.text('Core'));
    await tapOn(tester, saveButton);

    expect(find.byType(ExerciseFormScreen), findsNothing);
    expect(find.text('Plank'), findsOneWidget);
    expect(find.text('3 exercises'), findsOneWidget);
  });

  testWidgets('when saving fails, the form keeps the text', (tester) async {
    await pumpApp(tester);
    exercises.works = false;
    await tapOn(tester, find.byTooltip('Add exercise'));
    await tester.enterText(nameField, 'Plank');
    await tapOn(tester, find.text('Core'));
    await tapOn(tester, saveButton);

    expect(
      find.text('Could not save the exercise. Try again.'),
      findsOneWidget,
    );
    expect(find.text('Plank'), findsOneWidget);
  });

  testWidgets('only my own exercise has edit and delete', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.text('Squat'));
    expect(find.text('Edit exercise'), findsNothing);
    expect(find.text('Delete exercise'), findsNothing);
  });

  testWidgets('an edit shows on the details page at once', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.text('Row'));
    await tapOn(tester, find.text('Edit exercise'));
    expect(find.text('Row'), findsOneWidget); // the form is filled in

    await tester.enterText(nameField, 'Wide row');
    await tapOn(tester, find.text('Save changes'));
    expect(find.byType(ExerciseDetailsScreen), findsOneWidget);
    expect(find.text('Wide row'), findsOneWidget);
  });

  testWidgets('delete asks first, then goes back', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.text('Row'));
    await tapOn(tester, find.text('Delete exercise'));
    await tapOn(tester, find.text('Cancel'));
    expect(find.byType(ExerciseDetailsScreen), findsOneWidget);

    exercises.works = false;
    await tapOn(tester, find.text('Delete exercise'));
    await tapOn(tester, find.text('Delete'));
    expect(
      find.text('Could not delete the exercise. Try again.'),
      findsOneWidget,
    );

    exercises.works = true;
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tapOn(tester, find.text('Delete exercise'));
    await tapOn(tester, find.text('Delete'));
    expect(find.byType(ExerciseDetailsScreen), findsNothing);
    expect(find.text('Row'), findsNothing);
    expect(find.text('1 exercise'), findsOneWidget);
  });

  testWidgets('favourites, muscle and search work together', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.text('Favourites'));
    expect(find.text('No favourites yet'), findsOneWidget);
    await tapOn(tester, find.text('All'));

    await tapOn(tester, find.byTooltip('Add to favourites').first); // Row
    await tapOn(tester, find.text('Favourites'));
    expect(find.text('Row'), findsOneWidget);
    expect(find.text('Squat'), findsNothing);

    await tapOn(tester, find.text('Legs').first);
    expect(find.text('No exercises found'), findsOneWidget);
    await tapOn(tester, find.text('Back').first);
    expect(find.text('Row'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'squat');
    await tester.pump();
    expect(find.text('No exercises found'), findsOneWidget);
  });

  testWidgets('a heart that cannot be saved shows a message', (tester) async {
    await pumpApp(tester);
    favorites.works = false;
    await tapOn(tester, find.byTooltip('Add to favourites').first);
    expect(
      find.text('Could not save the favourite. Try again.'),
      findsOneWidget,
    );
  });

  testWidgets('everything fits with large text', (tester) async {
    await pumpApp(tester, textScale: 2);
    await tapOn(tester, find.byTooltip('Add exercise'));
    await tapOn(tester, saveButton);
    expect(tester.takeException(), isNull);
    await tapOn(tester, find.byTooltip('Back'));
    await tapOn(tester, find.text('Row'));
    await tester.ensureVisible(find.text('Delete exercise'));
    expect(tester.takeException(), isNull);
  });
}
