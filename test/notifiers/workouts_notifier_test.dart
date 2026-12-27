import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/models/workout_exercise.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/workouts_notifier.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/fake_supabase.dart';

class TestUserNotifier extends Notifier<String?> {
  @override
  String? build() => 'u1';

  void change(String? userId) => state = userId;
}

final testUserProvider = NotifierProvider<TestUserNotifier, String?>(
  TestUserNotifier.new,
);

/// The real Notifier, connected to the fake server.
class TestWorkoutsNotifier extends WorkoutsNotifier {
  TestWorkoutsNotifier(this.client);

  final SupabaseClient client;

  @override
  SupabaseClient get supabase => client;
}

void main() {
  late FakeSupabase server;
  late ProviderContainer container;

  WorkoutExercise exercise(String name, {int sets = 3}) {
    return WorkoutExercise(
      exerciseName: name,
      muscleGroup: 'legs',
      sets: sets,
      reps: 10,
      weightKg: 20,
    );
  }

  Workout workout({
    String? id,
    String title = 'Leg day',
    DateTime? date,
    List<WorkoutExercise>? exercises,
  }) {
    return Workout(
      id: id,
      title: title,
      workoutDate: date ?? DateTime(2026, 12, 20),
      durationMin: 45,
      exercises:
          exercises ??
          [exercise('Squat'), exercise('Lunge'), exercise('Leg press')],
    );
  }

  ListState<Workout> state() => container.read(workoutsProvider);
  WorkoutsNotifier notifier() => container.read(workoutsProvider.notifier);

  Future<void> waitForLoad() async {
    while (state().isLoading) {
      await Future.delayed(const Duration(milliseconds: 5));
    }
  }

  Future<Workout> addSavedWorkout() async {
    expect(await notifier().addItem(workout()), true);
    return state().items.first;
  }

  setUp(() async {
    server = FakeSupabase();
    await server.start();
    final client = SupabaseClient(server.url, 'test-key');
    container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWith(
          (ref) => ref.watch(testUserProvider),
        ),
        workoutsProvider.overrideWith(() => TestWorkoutsNotifier(client)),
      ],
    );
    container.listen(workoutsProvider, (previous, next) {});
    addTearDown(() async {
      container.dispose();
      await client.dispose();
      await server.stop();
    });
    await waitForLoad();
  });

  test('starts empty after loading', () {
    expect(state().items, isEmpty);
    expect(state().error, null);
  });

  test('creates a workout with three exercises', () async {
    expect(await notifier().addItem(workout()), true);

    expect(state().items.single.title, 'Leg day');
    expect(state().items.single.exercises.length, 3);
    for (final row in server.exercises) {
      expect(row['workout_id'], server.workouts.single['id']);
      expect(row['user_id'], 'u1');
    }
  });

  test('lists the newest workout first', () async {
    await notifier().addItem(
      workout(title: 'Old', date: DateTime(2026, 12, 1)),
    );
    await notifier().addItem(
      workout(title: 'New', date: DateTime(2026, 12, 21)),
    );

    expect(state().items.map((w) => w.title), ['New', 'Old']);
  });

  test('removes the new workout when its exercises fail', () async {
    server.failures.add('POST workout_exercises');

    expect(await notifier().addItem(workout()), false);

    expect(server.workouts, isEmpty);
    expect(state().error, 'Could not save the workout. Please try again.');
  });

  test('says so when the half-saved workout cannot be removed', () async {
    server.failures.addAll(['POST workout_exercises', 'DELETE workouts']);

    expect(await notifier().addItem(workout()), false);

    expect(server.workouts.length, 1);
    expect(state().items.length, 1);
    expect(state().error, contains('Please delete it from your history'));
  });

  test('edits a workout and replaces its exercises', () async {
    final saved = await addSavedWorkout();

    final isSaved = await notifier().editItem(
      workout(id: saved.id, title: 'New name', exercises: [exercise('Row')]),
    );

    expect(isSaved, true);
    expect(state().items.single.title, 'New name');
    expect(state().items.single.exercises.single.exerciseName, 'Row');
    expect(server.exercises.length, 1);
  });

  test('restores the original workout when an edit fails', () async {
    final saved = await addSavedWorkout();
    server.failures.add('POST workout_exercises');

    final isSaved = await notifier().editItem(
      workout(id: saved.id, title: 'New name', exercises: [exercise('Row')]),
    );

    expect(isSaved, false);
    expect(state().items.single.title, 'Leg day');
    expect(state().items.single.exercises.length, 3);
    expect(state().error, 'Could not save your changes. Please try again.');
  });

  test('says so when the original cannot be restored', () async {
    final saved = await addSavedWorkout();
    server.failures.addAll([
      'POST workout_exercises',
      'POST workout_exercises',
    ]);

    final isSaved = await notifier().editItem(workout(id: saved.id));

    expect(isSaved, false);
    expect(state().error, contains('only partly saved'));
  });

  test('deletes a workout together with its exercises', () async {
    final saved = await addSavedWorkout();

    expect(await notifier().deleteItem(saved.id!), true);

    expect(state().items, isEmpty);
    expect(server.exercises, isEmpty);
  });

  test('keeps the list when deleting fails', () async {
    final saved = await addSavedWorkout();
    server.failures.add('DELETE workouts');

    expect(await notifier().deleteItem(saved.id!), false);

    expect(state().items.length, 1);
    expect(state().error, 'Could not delete the workout. Please try again.');
  });

  test('shows a clear message when loading fails, and can retry', () async {
    server.failures.add('GET workouts');
    await notifier().load();
    expect(state().error, 'Could not load workouts. Please try again.');

    await notifier().load();
    expect(state().error, null);
  });

  test('sends nothing when the workout is not valid', () async {
    server.requests.clear();

    expect(await notifier().addItem(workout(title: ' ')), false);
    expect(await notifier().addItem(workout(exercises: [])), false);
    expect(
      await notifier().addItem(workout(exercises: [exercise('A', sets: 0)])),
      false,
    );
    expect(
      await notifier().addItem(
        workout(date: DateTime.now().add(const Duration(days: 1))),
      ),
      false,
    );

    expect(server.requests, isEmpty);
    expect(state().error, isNotNull);
  });

  test('logging out clears the workouts', () async {
    await addSavedWorkout();

    container.read(testUserProvider.notifier).change(null);

    expect(state().items, isEmpty);
    expect(state().isLoading, false);
  });

  test('a second user does not see the first user\'s workouts', () async {
    await addSavedWorkout();

    server.currentUser = 'u2';
    container.read(testUserProvider.notifier).change('u2');
    expect(state().items, isEmpty);
    await waitForLoad();

    expect(state().items, isEmpty);
  });

  test('a slow answer for the old user is ignored', () async {
    await addSavedWorkout();
    final u1Answer = Completer<void>();
    server.beforeSelect = (userId) async {
      if (userId == 'u1') await u1Answer.future;
    };

    final oldLoad = notifier().load();
    container.read(testUserProvider.notifier).change('u2');
    await waitForLoad();
    u1Answer.complete();
    await oldLoad;

    expect(state().items, isEmpty);
    expect(state().error, null);
  });
}
