import '../models/admin_user.dart';
import '../models/exercise.dart';

/// Which users the Users tab shows.
enum UserFilter { all, active, inactive, recent }

/// The order of the users on the Users tab.
enum UserSort { newest, name, workouts }

/// Returns the users that match the search text and the filter, sorted.
List<AdminUser> filterUsers(
  List<AdminUser> users, {
  String search = '',
  UserFilter filter = UserFilter.all,
  UserSort sort = UserSort.newest,
  DateTime? now,
}) {
  final text = search.trim().toLowerCase();

  final List<AdminUser> result = [];
  for (final user in users) {
    final textMatches =
        user.fullName.toLowerCase().contains(text) ||
        user.email.toLowerCase().contains(text);
    final filterMatches = switch (filter) {
      UserFilter.all => true,
      UserFilter.active => user.isActive(now: now),
      UserFilter.inactive => !user.isActive(now: now),
      UserFilter.recent => user.isRecent(now: now),
    };
    if (textMatches && filterMatches) result.add(user);
  }

  result.sort(
    (a, b) => switch (sort) {
      UserSort.newest => b.registeredAt.compareTo(a.registeredAt),
      UserSort.name => a.displayName.toLowerCase().compareTo(
        b.displayName.toLowerCase(),
      ),
      UserSort.workouts => b.workoutCount.compareTo(a.workoutCount),
    },
  );
  return result;
}

/// Returns the shared exercises that match every choice.
/// A null [muscle] or [equipment] means all of them.
List<Exercise> filterSharedExercises(
  List<Exercise> exercises, {
  String search = '',
  String? muscle,
  String? equipment,
  bool archived = false,
}) {
  final text = search.trim().toLowerCase();
  return [
    for (final exercise in exercises)
      if (exercise.isArchived == archived &&
          exercise.name.toLowerCase().contains(text) &&
          (muscle == null || exercise.muscleGroup == muscle) &&
          (equipment == null || exercise.equipment == equipment))
        exercise,
  ];
}

/// The equipment in the library, from A to Z, each written once.
List<String> equipmentChoices(List<Exercise> exercises) {
  final choices = {
    for (final exercise in exercises)
      if (exercise.equipment.isNotEmpty) exercise.equipment,
  };
  return choices.toList()..sort();
}
