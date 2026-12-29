import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/models/workout_exercise.dart';
import 'package:replog/screens/workouts/workout_form_screen.dart';

import '../helpers/fake_workouts_notifier.dart';
import '../helpers/number_wheel.dart';
import '../helpers/test_app.dart';

const plank = WorkoutExercise(
  exerciseId: 'e2',
  exerciseName: 'Plank',
  muscleGroup: 'core',
  sets: 2,
  reps: 1,
  weightKg: 0,
);

Workout leg({int minutes = 0}) => Workout(
  id: '1',
  title: 'Leg day',
  workoutDate: DateTime.now(),
  durationMin: minutes,
  exercises: const [squat, plank],
);

void main() {
  setUpAll(loadTestFont);

  late FakeWorkoutsNotifier notifier;

  Future<void> tapFinder(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens the workout from the Workouts tab and starts it.
  Future<void> start(
    WidgetTester tester, {
    int minutes = 0,
    Size size = const Size(390, 1600),
    double textScale = 1,
  }) async {
    notifier = FakeWorkoutsNotifier(ListState(items: [leg(minutes: minutes)]));
    await pumpApp(tester, notifier, size: size, textScale: textScale);
    await tapFinder(tester, find.text('Leg day'));
    await tapFinder(
      tester,
      find.text(minutes == 0 ? 'Start workout' : 'Do it again'),
    );
  }

  testWidgets('a workout saved for later waits until it is started', (
    tester,
  ) async {
    notifier = FakeWorkoutsNotifier(const ListState());
    await pumpApp(
      tester,
      notifier,
      formArgs: const WorkoutFormArgs(suggested: [squat]),
      isDone: false,
    );
    expect(find.byIcon(Icons.timer_rounded), findsNothing);
    await tester.enterText(find.byType(TextFormField).at(0), 'Leg day');
    await tapFinder(tester, find.text('Save workout'));

    expect(notifier.added.single.isPlanned, true);
    expect(
      find.text('Saved to your workouts. Open it to start.'),
      findsOneWidget,
    );
    expect(find.text('Ready to start'), findsOneWidget);
    expect(find.text('This week'), findsNothing);
    expect(find.text('0'), findsNWidgets(2)); // it does not count yet
  });

  testWidgets('marked sets and changed reps are saved, the rest is skipped', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('0 of 2 exercises finished'), findsOneWidget);

    await tapFinder(tester, find.byTooltip('Set 2').first);
    await pickNumber(tester, find.text('reps').first, -1);
    await pickNumber(tester, find.text('kg').first, 5);
    await tapFinder(tester, find.text('Skip this exercise').last);
    expect(find.text('Skipped'), findsOneWidget);
    expect(find.text('1 of 2 exercises finished'), findsOneWidget);

    await tapFinder(tester, find.text('Finish workout'));
    expect(find.text('Saved as skipped: Plank.'), findsOneWidget);
    await tapFinder(tester, find.text('Finish'));

    final saved = notifier.edited.single;
    expect(saved.id, '1');
    expect(saved.durationMin, 1);
    expect(saved.notes, 'Skipped: Plank');
    expect(saved.exercises.single.sets, 2);
    expect(saved.exercises.single.reps, 9);
    expect(saved.exercises.single.weightKg, 35);

    // Back on the details, which now show the done workout
    expect(find.text('Workout details'), findsOneWidget);
    expect(find.text('1 min'), findsOneWidget);
    expect(find.text('Do it again'), findsOneWidget);
  });

  testWidgets('a workout without a marked set cannot be finished', (
    tester,
  ) async {
    await start(tester);
    await tapFinder(tester, find.text('Finish workout'));

    expect(find.text('Mark at least one set first.'), findsOneWidget);
    expect(notifier.edited, isEmpty);
  });

  testWidgets('doing it again keeps the old workout', (tester) async {
    await start(tester, minutes: 45);
    await tapFinder(tester, find.byTooltip('Set 3'));
    await tapFinder(tester, find.byTooltip('Set 2').last);
    await tapFinder(tester, find.text('Finish workout'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(notifier.edited, isEmpty);
    expect(notifier.added.single.id, null);
    expect(notifier.added.single.exercises.length, 2);
  });

  testWidgets('the phone back button asks before leaving', (tester) async {
    await start(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Leave this workout?'), findsOneWidget);

    await tapFinder(tester, find.text('Cancel'));
    expect(find.text('Finish workout'), findsOneWidget);

    await tapFinder(tester, find.byTooltip('Leave workout'));
    await tapFinder(tester, find.text('Leave'));
    expect(find.text('Workout details'), findsOneWidget);
    expect(notifier.edited, isEmpty);
  });

  testWidgets('a failed save keeps the marked sets', (tester) async {
    await start(tester);
    await tapFinder(tester, find.byTooltip('Set 3'));
    await tapFinder(tester, find.byTooltip('Set 2').last);
    notifier.shouldFail = true;
    await tapFinder(tester, find.text('Finish workout'));

    expect(find.text('Fake failure'), findsOneWidget);
    expect(find.text('2 of 2 exercises finished'), findsOneWidget);
  });

  testWidgets('the timer moves, and stops while paused', (tester) async {
    await start(tester);

    // Real seconds, because the time comes from the phone's clock
    Future<void> wait() async {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 1100)),
      );
      await tester.pump(const Duration(seconds: 1));
    }

    await wait();
    expect(find.text('00:00'), findsNothing);

    await tapFinder(tester, find.byTooltip('Pause'));
    expect(find.text('Paused'), findsOneWidget);
    String time() => tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data ?? '')
        .firstWhere(RegExp(r'^\d\d:\d\d$').hasMatch);
    final paused = time();
    await wait();
    expect(time(), paused);

    await tapFinder(tester, find.byTooltip('Resume'));
    await wait();
    expect(time(), isNot(paused));
  });

  testWidgets('fits a small phone with the largest text', (tester) async {
    await start(tester);
    tester.view.physicalSize = const Size(320, 640);
    // The largest text Android offers
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.takeException(), null);
  });
}
