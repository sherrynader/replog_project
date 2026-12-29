import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/list_state.dart';
import '../../core/progress_stats.dart';
import '../../core/suggestion_rules.dart';
import '../../models/goal.dart';
import '../../notifiers/activities_notifier.dart';
import '../../notifiers/equipment_notifier.dart';
import '../../notifiers/exercises_notifier.dart';
import '../../notifiers/goals_notifier.dart';
import '../../notifiers/water_notifier.dart';

/// The other members' data, in the shape Member 5's calculations take.

final activityMinutesProvider = Provider<List<DatedMinutes>>(
  (ref) => [
    for (final activity in ref.watch(activitiesProvider).items)
      (date: activity.activityDate, minutes: activity.durationMin),
  ],
);

final waterAmountsProvider = Provider<List<DatedWater>>(
  (ref) => [
    for (final log in ref.watch(waterLogsProvider).items)
      (date: log.logDate, ml: log.amountMl),
  ],
);

/// The target the user set for a type of goal, or null when they have none.
final goalTargetProvider = Provider.family<double?, GoalType>((ref, type) {
  for (final goal in ref.watch(goalsProvider).items) {
    if (goal.type == type) return goal.target;
  }
  return null;
});

/// The exercises that can be suggested where the user trains.
final exerciseChoicesProvider = Provider<List<ExerciseChoice>>((ref) {
  final isAtHome = ref.watch(equipmentProvider) == 'home';
  return [
    for (final exercise in ref.watch(exercisesProvider).items)
      if (!isAtHome || fitsHome(exercise.equipment))
        if (!exercise.isArchived)
          (
            id: exercise.id!,
            name: exercise.name,
            muscleGroup: exercise.muscleGroup,
          ),
  ];
});

/// One state for a screen that needs several lists: loading while any list
/// has nothing to show yet, then the first error, else ready.
ListState<Object?> combinedState(List<ListState<Object?>> states) {
  if (states.any((state) => state.isLoading && state.items.isEmpty)) {
    return const ListState(isLoading: true);
  }
  for (final state in states) {
    if (state.error != null && state.items.isEmpty) {
      return ListState(error: state.error);
    }
  }
  return const ListState();
}
