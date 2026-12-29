import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/app_dates.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/models/workout_exercise.dart';
import 'package:replog/screens/workouts/workout_form_screen.dart';
import 'package:replog/widgets/exercise_entry_card.dart';
import 'package:replog/widgets/number_wheel_picker.dart';

import '../helpers/fake_workouts_notifier.dart';
import '../helpers/number_wheel.dart';
import '../helpers/test_app.dart';

void main() {
  setUpAll(loadTestFont);

  late FakeWorkoutsNotifier notifier;

  setUp(() => notifier = FakeWorkoutsNotifier(const ListState()));

  Future<void> addLunge(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Add exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pick Lunge'));
    await tester.pumpAndSettle();
  }

  /// The duration starts at 30, so 15 steps up gives 45.
  Future<void> fillHeader(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).at(0), 'Leg day');
    await pickNumber(tester, find.byIcon(Icons.timer_rounded), 15);
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Save workout'));
    await tester.pumpAndSettle();
  }

  testWidgets('saves a new workout with three exercises', (tester) async {
    await pumpApp(tester, notifier, formArgs: const WorkoutFormArgs());
    expect(find.text('New workout'), findsOneWidget);

    await fillHeader(tester);
    await addLunge(tester);
    await addLunge(tester);
    await addLunge(tester);
    // Every number box is still there under the demonstrations
    expect(find.text('sets'), findsNWidgets(3));
    await save(tester);

    final workout = notifier.added.single;
    expect(workout.title, 'Leg day');
    expect(workout.durationMin, 45);
    expect(workout.notes, null);
    expect(workout.exercises.length, 3);
    expect(workout.exercises.first.exerciseId, 'e9');
    expect(workout.exercises.first.exerciseName, 'Lunge');
    expect(workout.exercises.first.muscleGroup, 'legs');
    expect(find.text('Workouts'), findsOneWidget); // back on the history
  });

  testWidgets('starts with the default numbers', (tester) async {
    await pumpApp(tester, notifier, formArgs: const WorkoutFormArgs());
    await addLunge(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Leg day');
    await save(tester);

    final workout = notifier.added.single;
    expect(workout.durationMin, 30);
    expect(workout.exercises.single.sets, 3);
    expect(workout.exercises.single.reps, 12);
    expect(workout.exercises.single.weightKg, 0);
  });

  testWidgets('editing a plan keeps the day it was made', (tester) async {
    final day = DateTime(2026, 5, 1);
    final plan = Workout(
      id: 'w1',
      title: 'Leg day',
      workoutDate: day,
      durationMin: 0,
      exercises: const [
        WorkoutExercise(
          exerciseId: 'e9',
          exerciseName: 'Lunge',
          muscleGroup: 'legs',
          sets: 3,
          reps: 10,
          weightKg: 0,
        ),
      ],
    );
    await pumpApp(tester, notifier, formArgs: WorkoutFormArgs(existing: plan));
    await save(tester);
    expect(notifier.edited.single.workoutDate, day);
  });

  testWidgets('Cancel and closing the wheel keep the old number', (
    tester,
  ) async {
    await pumpApp(tester, notifier, formArgs: const WorkoutFormArgs());

    await openAndScroll(tester, find.text('30 min'), 5);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('30 min'), findsOneWidget);

    await openAndScroll(tester, find.text('30 min'), 5);
    await tester.tapAt(const Offset(10, 10)); // outside the sheet
    await tester.pumpAndSettle();
    expect(find.byType(NumberWheelPicker), findsNothing);
    expect(find.text('30 min'), findsOneWidget);
  });

  testWidgets('the wheel closes the keyboard and it stays closed', (
    tester,
  ) async {
    await pumpApp(tester, notifier, formArgs: const WorkoutFormArgs());
    await tester.showKeyboard(find.byType(TextFormField).at(0));
    expect(tester.testTextInput.isVisible, isTrue);

    await openAndScroll(tester, find.text('30 min'), 1);
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('31 min'), findsOneWidget);
  });

  testWidgets('each exercise keeps its own numbers', (tester) async {
    await pumpApp(tester, notifier, formArgs: const WorkoutFormArgs());
    await fillHeader(tester);
    await addLunge(tester);
    await pickNumber(tester, find.text('sets'), 1);
    await pickNumber(tester, find.text('reps'), -4);
    await pickNumber(tester, find.text('kg'), 25);

    // The first numbers stay when another exercise is added
    await addLunge(tester);
    await pickNumber(tester, find.text('kg').last, 5);
    await save(tester);

    final exercises = notifier.added.single.exercises;
    expect(exercises.first.sets, 4);
    expect(exercises.first.reps, 8);
    expect(exercises.first.weightKg, 12.5);
    expect(exercises.last.sets, 3);
    expect(exercises.last.reps, 12);
    expect(exercises.last.weightKg, 2.5);
  });

  testWidgets('editing starts the wheels at the saved numbers', (tester) async {
    final old = makeWorkout('1', 'Old day', DateTime(2026, 11, 2));
    notifier = FakeWorkoutsNotifier(ListState(items: [old]));
    await pumpApp(tester, notifier, formArgs: WorkoutFormArgs(existing: old));
    expect(find.text('45 min'), findsOneWidget);

    // One step from 45 and 32.5, not from the defaults
    await pickNumber(tester, find.text('45 min'), 1);
    await pickNumber(tester, find.text('kg'), -1);

    expect(find.text('46 min'), findsOneWidget);
    expect(find.text('32'), findsOneWidget);
  });

  testWidgets('cancelling the picker changes nothing', (tester) async {
    await pumpApp(tester, notifier, formArgs: const WorkoutFormArgs());
    await tester.tap(find.text('Add exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel picking'));
    await tester.pumpAndSettle();

    expect(find.byType(ExerciseEntryCard), findsNothing);
  });

  testWidgets('shows clear messages for an empty form', (tester) async {
    await pumpApp(tester, notifier, formArgs: const WorkoutFormArgs());
    await save(tester);

    expect(find.text('Enter a workout title'), findsOneWidget);
    expect(find.text('Add at least one exercise'), findsOneWidget);
    expect(notifier.added, isEmpty);
  });

  testWidgets('the wheels stop at the lowest and highest numbers', (
    tester,
  ) async {
    await pumpApp(
      tester,
      notifier,
      formArgs: const WorkoutFormArgs(suggested: [squat]),
    );
    await fillHeader(tester);
    await pickNumber(tester, find.text('sets'), -40);
    await pickNumber(tester, find.text('reps'), 200);
    await pickNumber(tester, find.text('kg'), 700);
    await save(tester);

    final exercise = notifier.added.single.exercises.single;
    expect(exercise.sets, 1);
    expect(exercise.reps, 100);
    expect(exercise.weightKg, 300);
  });

  testWidgets('prefills suggested exercises for a new workout', (tester) async {
    await pumpApp(
      tester,
      notifier,
      formArgs: const WorkoutFormArgs(suggested: [squat, squat]),
    );

    expect(find.text('New workout'), findsOneWidget);
    expect(find.byType(ExerciseEntryCard), findsNWidgets(2));
    expect(find.text('32.5'), findsNWidgets(2));
  });

  testWidgets('removes the chosen exercise only', (tester) async {
    await pumpApp(
      tester,
      notifier,
      formArgs: const WorkoutFormArgs(suggested: [squat]),
    );
    await addLunge(tester);
    await pickNumber(tester, find.text('sets').first, 4); // 3 becomes 7
    expect(find.text('7'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Remove Squat'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove Squat'));
    await tester.pumpAndSettle();

    expect(find.text('Squat'), findsNothing);
    expect(find.text('Lunge'), findsOneWidget);
    expect(find.text('7'), findsNothing);
    expect(tester.takeException(), null);
  });

  testWidgets('a failed save keeps everything filled in', (tester) async {
    notifier.shouldFail = true;
    await pumpApp(
      tester,
      notifier,
      formArgs: const WorkoutFormArgs(suggested: [squat]),
    );
    await fillHeader(tester);
    await save(tester);

    expect(find.text('Fake failure'), findsOneWidget);
    expect(find.text('45 min'), findsOneWidget);
    expect(find.text('32.5'), findsOneWidget);
    expect(find.text('Leg day'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
  });

  testWidgets('a second tap while saving is ignored', (tester) async {
    await pumpApp(
      tester,
      notifier,
      formArgs: const WorkoutFormArgs(suggested: [squat]),
    );
    await fillHeader(tester);

    await tester.tap(find.text('Save workout'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(CircularProgressIndicator));
    await tester.pumpAndSettle();

    expect(notifier.added.length, 1);
  });

  testWidgets('fits a small phone with the keyboard open', (tester) async {
    await pumpApp(
      tester,
      notifier,
      size: const Size(320, 568),
      textScale: 1.3,
      formArgs: const WorkoutFormArgs(suggested: [squat]),
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    await save(tester); // also shows every error message

    expect(find.text('Enter a workout title'), findsOneWidget);
    expect(tester.takeException(), null);
  });

  testWidgets('the wheel fits small phones and large text', (tester) async {
    await pumpApp(
      tester,
      notifier,
      size: const Size(320, 568),
      textScale: 1.3,
      formArgs: const WorkoutFormArgs(suggested: [squat]),
    );
    await openAndScroll(tester, find.text('kg'), 200);

    expect(find.text('132.5'), findsOneWidget);
    expect(tester.takeException(), null);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('132.5'), findsOneWidget);
    expect(tester.takeException(), null);
  });

  testWidgets('picks a date from last month, and Cancel keeps it', (
    tester,
  ) async {
    await pumpApp(
      tester,
      notifier,
      formArgs: const WorkoutFormArgs(suggested: [squat]),
    );
    final now = DateTime.now();
    final expected = DateTime(now.year, now.month - 1, 15);

    await tester.ensureVisible(find.text(formatDate(now)));
    await tester.tap(find.text(formatDate(now)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text(formatDate(expected)), findsOneWidget);

    await tester.tap(find.text(formatDate(expected)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('16'));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text(formatDate(expected)), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Leg day');
    await save(tester);
    expect(notifier.added.single.workoutDate, expected);
  });

  testWidgets('the date picker does not offer future dates', (tester) async {
    await pumpApp(tester, notifier, formArgs: const WorkoutFormArgs());
    await tester.tap(find.text(formatDate(DateTime.now())));
    await tester.pumpAndSettle();

    final picker = tester.widget<CalendarDatePicker>(
      find.byType(CalendarDatePicker),
    );
    expect(isToday(picker.lastDate), isTrue);
  });

  testWidgets('a saved number that is not on the wheel stays the same', (
    tester,
  ) async {
    const heavy = WorkoutExercise(
      exerciseId: 'e1',
      exerciseName: 'Squat',
      muscleGroup: 'legs',
      sets: 3,
      reps: 120,
      weightKg: 32.25,
    );
    final old = Workout(
      id: '1',
      title: 'Old day',
      workoutDate: DateTime(2026, 11, 2),
      durationMin: 320,
      exercises: const [heavy],
    );
    await pumpApp(tester, notifier, formArgs: WorkoutFormArgs(existing: old));

    // Opening each wheel and pressing Done changes nothing
    for (final (field, message) in [
      ('320 min', 'Now 320 min. Scroll to change it.'),
      ('reps', 'Now 120 reps. Scroll to change it.'),
      ('kg', 'Now 32.25 kg. Scroll to change it.'),
    ]) {
      await openAndScroll(tester, find.text(field), 0);
      expect(find.text(message), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    }
    expect(find.text('320 min'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(find.text('32.25'), findsOneWidget);

    // Scrolling still chooses a new number
    await openAndScroll(tester, find.text('kg'), 2);
    expect(find.textContaining('Scroll to change it.'), findsNothing);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('33.5'), findsOneWidget);
  });

  testWidgets('screen readers know the boxes are buttons', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      notifier,
      formArgs: const WorkoutFormArgs(suggested: [squat]),
    );

    for (final text in [formatDate(DateTime.now()), '30 min', 'sets', 'kg']) {
      expect(
        tester.getSemantics(find.text(text)),
        isSemantics(isButton: true, hasTapAction: true),
      );
    }
    handle.dispose();
  });
}
