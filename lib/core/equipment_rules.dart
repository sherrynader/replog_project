/// The equipment the user can choose: a word to look for in the equipment of
/// an exercise, then the text for the user. The first word found counts, so a
/// "Cable machine" is a cable and not another machine.
const Map<String, String> equipmentNames = {
  'dumbbell': 'Dumbbells',
  'barbell': 'Barbell',
  'pull-up': 'Pull-up bar',
  'cable': 'Cable machine',
  'machine': 'Other machines',
  'bench': 'Bench',
};

/// True when an exercise with this [equipment] can be done with [mine].
/// Bodyweight always fits, and so does equipment that is not in the list,
/// because then the user wrote it on an exercise of their own.
bool fitsEquipment(String equipment, Set<String> mine) {
  final text = equipment.toLowerCase();
  for (final word in equipmentNames.keys) {
    if (text.contains(word)) return mine.contains(word);
  }
  return true;
}

/// What the user has, such as "Dumbbells, Bench", or "all" or "none".
String equipmentText(Set<String> mine) {
  if (mine.isEmpty) return 'none';
  if (mine.length == equipmentNames.length) return 'all';
  return [
    for (final item in equipmentNames.entries)
      if (mine.contains(item.key)) item.value,
  ].join(', ');
}
