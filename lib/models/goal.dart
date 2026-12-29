/// The four goals a user can set, in the order the app shows them.
enum GoalType {
  weeklyWorkouts(
    'weekly_workouts',
    'Workouts per week',
    'workouts',
    'Counts every workout you finish. A new week starts on Saturday.',
  ),
  weeklyActiveMinutes(
    'weekly_active_minutes',
    'Active minutes per week',
    'min',
    'Adds the minutes of your workouts and activities.',
  ),
  dailyWater(
    'daily_water_ml',
    'Water per day',
    'ml',
    'Counts the water you add on the Activity tab. It starts again every day.',
  ),
  targetWeight(
    'target_weight_kg',
    'Target weight',
    'kg',
    'Compares your target with the weights you add on the Progress page.',
  );

  const GoalType(this.databaseName, this.label, this.unit, this.detail);

  /// The value saved in the type column.
  final String databaseName;

  /// The text on screen.
  final String label;
  final String unit;

  /// What the app counts for this goal.
  final String detail;
}

/// One goal: a row of the goals table. A user has one goal for each type.
class Goal {
  const Goal({this.id, this.userId, required this.type, required this.target});

  // The database creates these, so they are null before saving.
  final String? id;
  final String? userId;

  final GoalType type;
  final double target;

  factory Goal.fromMap(Map<String, dynamic> map) {
    return Goal(
      id: map['id'] as String?,
      userId: map['user_id'] as String?,
      type: GoalType.values.firstWhere(
        (type) => type.databaseName == map['type'],
      ),
      // Supabase can send 58 or 58.5, so read a num and convert it.
      target: (map['target'] as num).toDouble(),
    );
  }

  /// The values to save. The database fills in id and user_id.
  Map<String, dynamic> toMap() {
    return {'type': type.databaseName, 'target': target};
  }
}
