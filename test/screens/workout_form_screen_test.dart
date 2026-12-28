import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/screens/workouts/workout_form_screen.dart';
import 'package:replog/widgets/exercise_entry_card.dart';

import '../helpers/fake_workouts_notifier.dart';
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

  /// The title is field 0 and the duration is field 1.
  Future<void> fillHeader(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).at(0), 'Leg day');
    await tester.enterText(find.byType(TextFormField).at(1), '45');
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

  testWidgets('tapping "min" or the timer selects the minutes field', (
    tester,
  ) async {
    await pumpApp(tester, notifier, formArgs: const WorkoutFormArgs());

    for (final target in [find.text('min'), find.byIcon(Icons.timer_rounded)]) {
      await tester.tap(find.byType(TextFormField).at(0)); // the title
      await tester.pump();
      await tester.tap(target);
      await tester.pump();

      final minutes = tester.widget<EditableText>(
        find.byType(EditableText).at(1),
      );
      expect(minutes.focusNode.hasFocus, isTrue);
    }
  });

  testWidgets('the minutes line up with "min"', (tester) async {
    await pumpApp(tester, notifier, formArgs: const WorkoutFormArgs());
    await fillHeader(tester);
    await tester.pump();

    final number = tester.getRect(find.byType(EditableText).at(1));
    final unit = tester.getRect(find.text('min'));
    expect((number.center.dy - unit.center.dy).abs(), lessThan(1.5));
    expect(unit.left - number.right, lessThan(12)); // right next to it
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

  testWidgets('checks sets, reps and weight', (tester) async {
    await pumpApp(
      tester,
      notifier,
      formArgs: const WorkoutFormArgs(suggested: [squat]),
    );
    await fillHeader(tester);
    await tester.enterText(find.byType(TextFormField).at(2), '0');
    await tester.enterText(find.byType(TextFormField).at(3), '');
    await tester.enterText(find.byType(TextFormField).at(4), '1.2.3');
    await save(tester);

    expect(find.text('Sets: above 0'), findsOneWidget);
    expect(find.text('Reps: above 0'), findsOneWidget);
    expect(find.text('Kg: 0 or more'), findsOneWidget);
    expect(notifier.added, isEmpty);
  });

  testWidgets('refuses a weight the database cannot hold', (tester) async {
    await pumpApp(
      tester,
      notifier,
      formArgs: const WorkoutFormArgs(suggested: [squat]),
    );
    await fillHeader(tester);
    await tester.enterText(find.byType(TextFormField).at(4), '10000');
    await save(tester);

    expect(find.text('Kg: too high'), findsOneWidget);
    expect(notifier.added, isEmpty);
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
    // Typing first checks that a focused field can be removed safely
    await tester.ensureVisible(find.text('Squat'));
    await tester.enterText(find.byType(TextFormField).at(2), '7');
    await tester.tap(find.byTooltip('Remove Squat'));
    await tester.pumpAndSettle();

    expect(find.text('Squat'), findsNothing);
    expect(find.text('Lunge'), findsOneWidget);
    expect(find.text('7'), findsNothing);
    expect(tester.takeException(), null);
  });

  testWidgets('a failed save keeps everything typed', (tester) async {
    notifier.shouldFail = true;
    await pumpApp(
      tester,
      notifier,
      formArgs: const WorkoutFormArgs(suggested: [squat]),
    );
    await fillHeader(tester);
    await save(tester);

    expect(find.text('Fake failure'), findsOneWidget);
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
}
