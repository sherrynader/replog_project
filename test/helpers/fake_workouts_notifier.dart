import 'package:replog/core/list_state.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/notifiers/workouts_notifier.dart';

/// Keeps workouts in memory, so the screens can be tested without Supabase.
class FakeWorkoutsNotifier extends WorkoutsNotifier {
  FakeWorkoutsNotifier(this.firstState);

  final ListState<Workout> firstState;

  bool shouldFail = false;
  int loadCount = 0;
  final List<Workout> added = [];
  final List<Workout> edited = [];

  @override
  ListState<Workout> build() => firstState;

  @override
  Future<void> load() async {
    loadCount++;
    state = ListState(items: state.items);
  }

  @override
  Future<bool> addItem(Workout workout) async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (_fails()) return false;
    added.add(workout);
    state = ListState(items: [workout, ...state.items]);
    return true;
  }

  @override
  Future<bool> editItem(Workout workout) async {
    if (_fails()) return false;
    edited.add(workout);
    state = ListState(
      items: [
        for (final item in state.items) item.id == workout.id ? workout : item,
      ],
    );
    return true;
  }

  @override
  Future<bool> deleteItem(String workoutId) async {
    if (_fails()) return false;
    state = ListState(
      items: state.items.where((item) => item.id != workoutId).toList(),
    );
    return true;
  }

  bool _fails() {
    if (shouldFail) {
      state = ListState(items: state.items, error: 'Fake failure');
    }
    return shouldFail;
  }
}
