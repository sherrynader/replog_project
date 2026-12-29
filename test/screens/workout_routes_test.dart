import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/app.dart';
import 'package:replog/core/app_router.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/notifiers/exercises_notifier.dart';
import 'package:replog/notifiers/workouts_notifier.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/widgets/exercise_entry_card.dart';

import '../helpers/fake_workouts_notifier.dart';
import '../helpers/logged_in.dart';
import '../helpers/number_wheel.dart';
import '../helpers/test_app.dart';

/// Checks that the workout screens are connected to the rest of the app.
void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  Future<void> pumpRealApp(
    WidgetTester tester,
    FakeWorkoutsNotifier notifier,
  ) async {
    appRouter.go('/');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...loggedIn,
          workoutsProvider.overrideWith(() => notifier),
          // Four exercises for each muscle, so a workout can be suggested
          exercisesProvider.overrideWithBuild(
            (ref, notifier) => ListState(
              items: [
                for (final muscle in muscleGroups)
                  for (int i = 1; i <= 4; i++)
                    Exercise(
                      id: '$muscle-$i',
                      name: '$muscle $i',
                      muscleGroup: muscle,
                    ),
              ],
            ),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the Workouts tab opens a workout', (tester) async {
    final workout = makeWorkout('1', 'Morning legs', DateTime.now());
    await pumpRealApp(
      tester,
      FakeWorkoutsNotifier(ListState(items: [workout])),
    );

    await tester.tap(find.byTooltip('Workouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning legs'));
    await tester.pumpAndSettle();

    expect(find.text('Workout details'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
  });

  testWidgets('a suggested workout opens in the form and saves', (
    tester,
  ) async {
    final notifier = FakeWorkoutsNotifier(const ListState());
    await pumpRealApp(tester, notifier);

    appRouter.push('/suggestion');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use this workout'));
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseEntryCard), findsNWidgets(4));

    // The name is filled in already
    await tester.tap(find.text('Already done'));
    await tester.pumpAndSettle();
    await pickNumber(tester, find.text('30 min'), 5);
    await tester.tap(find.text('Save workout'));
    await tester.pumpAndSettle();

    expect(notifier.added.single.durationMin, 35);
    expect(notifier.added.single.exercises.length, 4);
    expect(notifier.added.single.title, endsWith('day'));

    // Back on Home, and not on another suggestion
    expect(find.text('Use this workout'), findsNothing);
    expect(find.text('workouts this week'), findsOneWidget);
  });

  testWidgets('the details route without a workout goes back to the tabs', (
    tester,
  ) async {
    await pumpRealApp(tester, FakeWorkoutsNotifier(const ListState()));
    appRouter.go('/workouts/details');
    await tester.pumpAndSettle();

    expect(find.text('workouts this week'), findsOneWidget);
    expect(tester.takeException(), null);
  });
}
