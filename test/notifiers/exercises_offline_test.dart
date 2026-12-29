import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/exercise_storage.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/exercises_notifier.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Keeps the copy in a list, because tests have no phone to save it on.
class FakeStorage extends ExerciseStorage {
  FakeStorage(this.saved, {this.isBroken = false});

  List<Exercise> saved;
  final bool isBroken;

  @override
  Future<List<Exercise>> read(String userId) async {
    if (isBroken) throw Exception('No storage');
    return saved;
  }
}

/// Fails every time it needs Supabase, as if there is no internet.
class OfflineExercisesNotifier extends ExercisesNotifier {
  OfflineExercisesNotifier(this.storage);

  @override
  final ExerciseStorage storage;

  @override
  SupabaseClient get supabase => throw Exception('No internet');
}

void main() {
  const plank = Exercise(id: '1', name: 'Plank', muscleGroup: 'core');

  Future<ProviderContainer> loadWith(FakeStorage storage) async {
    final container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWithValue('u1'),
        exercisesProvider.overrideWith(() => OfflineExercisesNotifier(storage)),
      ],
    );
    addTearDown(container.dispose);
    await container.read(exercisesProvider.notifier).load();
    return container;
  }

  test('without internet, the copy on the phone is shown', () async {
    final container = await loadWith(FakeStorage([plank]));
    final state = container.read(exercisesProvider);
    expect(state.items.single.name, 'Plank');
    expect(state.isLoading, isFalse);
  });

  test('without internet and without a copy, there is an error', () async {
    final container = await loadWith(FakeStorage([]));
    expect(container.read(exercisesProvider).items, isEmpty);
    expect(container.read(exercisesProvider).error, isNotNull);
  });

  test('a problem with the phone storage does not crash the app', () async {
    final container = await loadWith(FakeStorage([], isBroken: true));
    expect(container.read(exercisesProvider).error, isNotNull);
  });
}
