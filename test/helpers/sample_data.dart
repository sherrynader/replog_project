import 'package:flutter_riverpod/misc.dart';

import 'package:replog/core/app_dates.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/activity.dart';
import 'package:replog/models/exercise.dart' show Exercise;
import 'package:replog/models/goal.dart';
import 'package:replog/models/profile.dart';
import 'package:replog/models/water_log.dart';
import 'package:replog/models/weight_log.dart';
import 'package:replog/models/workout.dart';
import 'package:replog/models/workout_exercise.dart';
import 'package:replog/notifiers/activities_notifier.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/exercises_notifier.dart';
import 'package:replog/notifiers/goals_notifier.dart';
import 'package:replog/notifiers/profile_notifier.dart';
import 'package:replog/notifiers/water_notifier.dart';
import 'package:replog/notifiers/weight_notifier.dart';
import 'package:replog/notifiers/workouts_notifier.dart';

/// Made-up data for the tests, so they need no login and no
/// internet. The app itself never uses it.

/// [days] before today, so the numbers never go out of date.
DateTime _daysAgo(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days);
}

Workout _workout(int daysAgo, String title, int min, List<String> muscles) {
  return Workout(
    id: '$daysAgo',
    title: title,
    workoutDate: _daysAgo(daysAgo),
    durationMin: min,
    exercises: [
      for (final muscle in muscles)
        WorkoutExercise(
          exerciseId: '$muscle-1',
          exerciseName: _names[muscle]!.first,
          muscleGroup: muscle,
          sets: 3,
          reps: 10,
          weightKg: muscle == 'core' ? 0 : 30,
        ),
    ],
  );
}

const Map<String, List<String>> _names = {
  'chest': ['Bench press', 'Push-up', 'Chest fly', 'Incline press', 'Dips'],
  'back': ['Seated row', 'Pull-up', 'Lat pulldown', 'Deadlift', 'Back raise'],
  'legs': ['Squat', 'Lunge', 'Leg press', 'Leg curl', 'Calf raise'],
  'shoulders': [
    'Shoulder press',
    'Lateral raise',
    'Front raise',
    'Shrug',
    'Face pull',
  ],
  'arms': [
    'Biceps curl',
    'Triceps dip',
    'Hammer curl',
    'Pushdown',
    'Wrist curl',
  ],
  'core': ['Plank', 'Crunch', 'Leg raise', 'Russian twist', 'Side plank'],
};

/// Puts made-up data into the providers Member 5's screens read. [isEmpty]
/// is a brand-new user. Leave out [withUser] when the test has its own user.
List<Override> sampleOverrides({
  ListState<Workout>? workouts,
  bool isEmpty = false,
  int? goal = 4,
  bool withUser = true,
  bool withActivities = true,
  bool withWorkouts = true,
  bool withExercises = true,
  List<Activity>? activities,
}) {
  // Each list is empty for a new user
  ListState<T> list<T>(List<T> items) => ListState(items: isEmpty ? [] : items);

  return [
    if (withUser) ...[
      // No id, so nothing tries to reach Supabase
      currentUserIdProvider.overrideWithValue(null),
      profileProvider.overrideWithBuild(
        (ref, notifier) => const Profile(
          id: 'preview',
          fullName: 'Sara',
          fitnessGoal: 'build_muscle',
          level: 'beginner',
        ),
      ),
    ],
    if (withWorkouts)
      workoutsProvider.overrideWithBuild(
        (ref, notifier) =>
            workouts ??
            list([
              _workout(0, 'Push day', 45, ['chest', 'shoulders']),
              _workout(2, 'Back and arms', 50, ['back', 'arms']),
              _workout(9, 'Core session', 20, ['core']),
              _workout(16, 'Leg day', 40, ['legs']),
            ]),
      ),
    if (withActivities)
      activitiesProvider.overrideWith(
        () => SampleActivitiesNotifier(
          list(activities ?? [_walk('1', 0, 42), _walk('2', 8, 30)]),
        ),
      ),
    waterLogsProvider.overrideWith(
      () => SampleWaterNotifier(
        list([
          WaterLog(id: '1', amountMl: 750, logDate: _daysAgo(0)),
          WaterLog(id: '2', amountMl: 500, logDate: _daysAgo(0)),
        ]),
      ),
    ),
    goalsProvider.overrideWith(
      () => SampleGoalsNotifier(
        list([
          if (goal != null)
            Goal(
              id: '1',
              type: GoalType.weeklyWorkouts,
              target: goal.toDouble(),
            ),
          const Goal(id: '2', type: GoalType.weeklyActiveMinutes, target: 200),
          const Goal(id: '3', type: GoalType.dailyWater, target: 2000),
          const Goal(id: '4', type: GoalType.targetWeight, target: 58),
        ]),
      ),
    ),
    if (withExercises)
      exercisesProvider.overrideWithBuild(
        (ref, notifier) => ListState(
          items: [
            for (final entry in _names.entries)
              for (var i = 0; i < entry.value.length; i++)
                Exercise(
                  id: '${entry.key}-${i + 1}',
                  name: entry.value[i],
                  muscleGroup: entry.key,
                ),
          ],
        ),
      ),
    weightLogsProvider.overrideWith(
      () => SampleWeightNotifier(isEmpty ? const ListState() : null),
    ),
  ];
}

Activity _walk(String id, int daysAgo, int min) {
  return Activity(
    id: id,
    type: ActivityType.walk,
    durationMin: min,
    activityDate: _daysAgo(daysAgo),
  );
}

/// Weights kept in memory, so the preview can add, edit and delete them.
class SampleWeightNotifier extends WeightNotifier {
  SampleWeightNotifier([this.start]);

  /// The entries to begin with, or null for the made-up ones.
  final ListState<WeightLog>? start;

  /// Acts like a reload that lost the connection, keeping the entries.
  void failReload(String message) {
    state = ListState(items: state.items, isLoading: true);
    state = ListState(items: state.items, error: message);
  }

  /// Set by a test to act like a delete that lost the connection.
  bool failsToDelete = false;

  // Numbers new entries, as the database would
  int _nextId = 4;

  @override
  ListState<WeightLog> build() {
    return start ??
        ListState(
          items: [
            WeightLog(id: '3', weightKg: 62.5, logDate: DateTime(2026, 12, 26)),
            WeightLog(id: '2', weightKg: 63, logDate: DateTime(2026, 12, 12)),
            WeightLog(id: '1', weightKg: 64, logDate: DateTime(2026, 12, 1)),
          ],
        );
  }

  @override
  Future<void> load() async {}

  @override
  Future<bool> addItem(WeightLog log) async {
    if (!_isValid(log)) return false;

    final same = entryOn(state.items, log.logDate);
    final saved = WeightLog(
      id: same?.id ?? '${_nextId++}',
      weightKg: log.weightKg,
      logDate: log.logDate,
    );
    _show([...state.items.where((item) => item.id != saved.id), saved]);
    return true;
  }

  @override
  Future<bool> editItem(WeightLog log) async {
    if (!_isValid(log)) return false;

    _show([
      for (final item in state.items)
        if (item.id != log.id && !isToday(item.logDate, now: log.logDate)) item,
      log,
    ]);
    return true;
  }

  @override
  Future<bool> deleteItem(String id) async {
    if (failsToDelete) {
      state = ListState(items: state.items, error: 'Could not delete.');
      return false;
    }
    _show(state.items.where((item) => item.id != id).toList());
    return true;
  }

  bool _isValid(WeightLog log) {
    final problem = checkWeight(log.weightKg) ?? checkWeightDate(log.logDate);
    if (problem == null) return true;

    state = ListState(items: state.items, error: problem);
    return false;
  }

  void _show(List<WeightLog> items) {
    items.sort((a, b) => b.logDate.compareTo(a.logDate));
    state = ListState(items: items);
  }
}

// Numbers new drinks, activities and goals, as the database would
int _nextId = 100;
String _newId() => '${_nextId++}';

/// Water kept in memory, the latest drink first, so the preview can add and
/// undo it.
class SampleWaterNotifier extends WaterNotifier {
  SampleWaterNotifier(this.start);

  final ListState<WaterLog> start;

  @override
  ListState<WaterLog> build() => start;

  @override
  Future<void> load() async {}

  @override
  Future<bool> addItem(WaterLog log) async {
    final saved = WaterLog(
      id: _newId(),
      amountMl: log.amountMl,
      logDate: log.logDate,
    );
    state = ListState(items: [saved, ...state.items]);
    return true;
  }

  @override
  Future<bool> deleteItem(String id) async {
    state = ListState(
      items: state.items.where((item) => item.id != id).toList(),
    );
    return true;
  }
}

/// Activities kept in memory, newest first, so the preview can add, edit and
/// delete them.
class SampleActivitiesNotifier extends ActivitiesNotifier {
  SampleActivitiesNotifier(this.start);

  final ListState<Activity> start;

  @override
  ListState<Activity> build() => start;

  @override
  Future<void> load() async {}

  @override
  Future<bool> addItem(Activity activity) => _put(activity, _newId());

  @override
  Future<bool> editItem(Activity activity) => _put(activity, activity.id!);

  @override
  Future<bool> deleteItem(String id) async {
    state = ListState(
      items: state.items.where((item) => item.id != id).toList(),
    );
    return true;
  }

  Future<bool> _put(Activity activity, String id) async {
    final problem =
        checkDuration(activity.durationMin) ??
        checkDistance(activity.distanceKm) ??
        checkActivityDate(activity.activityDate);
    if (problem != null) {
      state = ListState(items: state.items, error: problem);
      return false;
    }

    final saved = Activity(
      id: id,
      type: activity.type,
      durationMin: activity.durationMin,
      distanceKm: activity.distanceKm,
      activityDate: activity.activityDate,
    );
    final items = [saved, ...state.items.where((item) => item.id != id)];
    items.sort((a, b) => b.activityDate.compareTo(a.activityDate));
    state = ListState(items: items);
    return true;
  }
}

/// Goals kept in memory, in the order of GoalType, so the preview can add,
/// edit and delete them.
class SampleGoalsNotifier extends GoalsNotifier {
  SampleGoalsNotifier(this.start);

  final ListState<Goal> start;

  @override
  ListState<Goal> build() => start;

  @override
  Future<void> load() async {}

  @override
  Future<bool> addItem(Goal goal) => _put(goal, _newId());

  @override
  Future<bool> editItem(Goal goal) => _put(goal, goal.id!);

  @override
  Future<bool> deleteItem(String id) async {
    state = ListState(
      items: state.items.where((item) => item.id != id).toList(),
    );
    return true;
  }

  Future<bool> _put(Goal goal, String id) async {
    final isTaken = state.items.any(
      (item) => item.type == goal.type && item.id != id,
    );
    final problem = isTaken
        ? 'You already have this goal. Edit it instead.'
        : checkTarget(goal.type, goal.target);
    if (problem != null) {
      state = ListState(items: state.items, error: problem);
      return false;
    }

    final items = [
      ...state.items.where((item) => item.id != id),
      Goal(id: id, type: goal.type, target: goal.target),
    ];
    items.sort((a, b) => a.type.index.compareTo(b.type.index));
    state = ListState(items: items);
    return true;
  }
}
