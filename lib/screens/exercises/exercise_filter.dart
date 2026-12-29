import '../../models/exercise.dart';

/// Returns the exercises that match the search text, the muscle group and
/// the favourites. An empty [search] matches every name, a null [muscle]
/// every group, and null [favoriteIds] means the favourites filter is off.
/// Archived exercises are always left out.
List<Exercise> filterExercises(
  List<Exercise> exercises, {
  String search = '',
  String? muscle,
  Set<String>? favoriteIds,
}) {
  final text = search.trim().toLowerCase();

  final List<Exercise> result = [];
  for (final exercise in exercises) {
    if (exercise.isArchived) continue;

    final nameMatches = exercise.name.toLowerCase().contains(text);
    final muscleMatches = muscle == null || exercise.muscleGroup == muscle;
    final favoriteMatches =
        favoriteIds == null || favoriteIds.contains(exercise.id);

    // All three must be true for the exercise to stay in the list.
    if (nameMatches && muscleMatches && favoriteMatches) result.add(exercise);
  }
  return result;
}
