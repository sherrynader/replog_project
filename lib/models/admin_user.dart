/// One user as the Admin Portal shows them: a row of admin_users().
/// It never holds a password, because the database does not send one.
class AdminUser {
  const AdminUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.registeredAt,
    this.avatarUrl,
    this.workoutCount = 0,
    this.totalMinutes = 0,
    this.lastWorkout,
  });

  final String id;
  final String fullName;
  final String email;
  final DateTime registeredAt;
  final String? avatarUrl;
  final int workoutCount;
  final int totalMinutes;

  /// The day of the most recent workout, or null when there is none.
  final DateTime? lastWorkout;

  /// The name, or a short text for users who did not fill it in.
  String get displayName => fullName.isEmpty ? 'No name yet' : fullName;

  /// The average length of a workout in minutes. 0 without workouts.
  int get averageMinutes {
    return workoutCount == 0 ? 0 : (totalMinutes / workoutCount).round();
  }

  /// Active means at least one workout in the last 7 days, today included.
  bool isActive({DateTime? now}) => _isInLastWeek(lastWorkout, now);

  /// Recent means registered in the last 7 days, today included.
  bool isRecent({DateTime? now}) => _isInLastWeek(registeredAt, now);

  bool _isInLastWeek(DateTime? date, DateTime? now) {
    if (date == null) return false;
    final today = now ?? DateTime.now();
    final firstDay = DateTime(today.year, today.month, today.day - 6);
    final nextDay = DateTime(today.year, today.month, today.day + 1);
    return !date.isBefore(firstDay) && date.isBefore(nextDay);
  }

  factory AdminUser.fromMap(Map<String, dynamic> map) {
    final lastWorkout = map['last_workout'] as String?;

    return AdminUser(
      id: map['id'] as String,
      fullName: (map['full_name'] as String? ?? '').trim(),
      email: map['email'] as String? ?? '',
      // Supabase sends this time in UTC
      registeredAt: DateTime.parse(map['registered_at'] as String).toLocal(),
      avatarUrl: map['avatar_url'] as String?,
      workoutCount: map['workout_count'] as int,
      totalMinutes: map['total_minutes'] as int,
      lastWorkout: lastWorkout == null ? null : DateTime.parse(lastWorkout),
    );
  }
}
