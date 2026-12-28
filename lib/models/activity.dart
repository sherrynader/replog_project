import '../core/app_dates.dart';

/// The kinds of activity the database accepts.
enum ActivityType {
  walk('Walk'),
  run('Run'),
  cycle('Cycle'),
  swim('Swim'),
  other('Other');

  const ActivityType(this.label);

  /// The text on screen. The database saves the name, such as walk.
  final String label;
}

/// One walk, run or other activity: a row of the activities table.
class Activity {
  const Activity({
    this.id,
    this.userId,
    required this.type,
    required this.durationMin,
    this.distanceKm,
    required this.activityDate,
  });

  // The database creates these, so they are null before saving.
  final String? id;
  final String? userId;

  final ActivityType type;
  final int durationMin;

  /// Optional, so it is null when the user left it out.
  final double? distanceKm;
  final DateTime activityDate;

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'] as String?,
      userId: map['user_id'] as String?,
      type: ActivityType.values.byName(map['type'] as String),
      durationMin: map['duration_min'] as int,
      // Supabase can send 3 or 3.4, so read a num and convert it.
      distanceKm: (map['distance_km'] as num?)?.toDouble(),
      activityDate: DateTime.parse(map['activity_date'] as String),
    );
  }

  /// The values to save. The database fills in id and user_id.
  Map<String, dynamic> toMap() {
    return {
      'type': type.name,
      'duration_min': durationMin,
      'distance_km': distanceKm,
      'activity_date': toDatabaseDate(activityDate),
    };
  }
}
