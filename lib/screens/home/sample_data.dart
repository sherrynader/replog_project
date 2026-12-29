import 'package:flutter_riverpod/misc.dart';

import '../../core/app_dates.dart';
import '../../core/list_state.dart';
import '../../models/activity.dart';
import '../../models/exercise.dart' show Exercise;
import '../../models/goal.dart';
import '../../models/profile.dart';
import '../../models/water_log.dart';
import '../../models/weight_log.dart';
import '../../models/workout.dart';
import '../../models/workout_exercise.dart';
import '../../notifiers/activities_notifier.dart';
import '../../notifiers/auth_notifier.dart';
import '../../notifiers/exercises_notifier.dart';
import '../../notifiers/goals_notifier.dart';
import '../../notifiers/profile_notifier.dart';
import '../../notifiers/water_notifier.dart';
import '../../notifiers/weight_notifier.dart';
import '../../notifiers/workouts_notifier.dart';

/// Made-up data for the preview and for tests, so neither needs a login or
/// the internet. The app itself never uses it.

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
      activitiesProvider.overrideWithBuild(
        (ref, notifier) => list(activities ?? [_walk(0, 42), _walk(8, 30)]),
      ),
    waterLogsProvider.overrideWithBuild(
      (ref, notifier) => list([
        WaterLog(amountMl: 750, logDate: _daysAgo(0)),
        WaterLog(amountMl: 500, logDate: _daysAgo(0)),
      ]),
    ),
    goalsProvider.overrideWithBuild(
      (ref, notifier) => ListState(
        items: [
          if (goal != null && !isEmpty)
            Goal(type: GoalType.weeklyWorkouts, target: goal.toDouble()),
          if (!isEmpty) ...const [
            Goal(type: GoalType.weeklyActiveMinutes, target: 200),
            Goal(type: GoalType.dailyWater, target: 2000),
            Goal(type: GoalType.targetWeight, target: 58),
          ],
        ],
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

Activity _walk(int daysAgo, int min) {
  return Activity(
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
