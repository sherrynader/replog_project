import '../../models/exercise.dart';

/// Returns the exercises that match the search text and the muscle group.
/// An empty [search] matches every name, and a null [muscle] every group.
List<Exercise> filterExercises(
  List<Exercise> exercises, {
  String search = '',
  String? muscle,
}) {
  final text = search.trim().toLowerCase();

  final List<Exercise> result = [];
  for (final exercise in exercises) {
    final nameMatches = exercise.name.toLowerCase().contains(text);
    final muscleMatches = muscle == null || exercise.muscleGroup == muscle;

    // Both must be true for the exercise to stay in the list.
    if (nameMatches && muscleMatches) result.add(exercise);
  }
  return result;
}
