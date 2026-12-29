/// A name with a number, such as Squat: 12. Used by the charts.
typedef NameCount = ({String name, int count});

/// The number on one day, such as the users on 27 Dec.
typedef DayCount = ({DateTime day, int count});

/// The numbers of the admin dashboard: the answer of admin_dashboard().
class AdminStats {
  const AdminStats({
    required this.today,
    this.totalUsers = 0,
    this.activeUsers = 0,
    this.totalWorkouts = 0,
    this.totalExercises = 0,
    this.newUsersThisWeek = 0,
    this.workoutsThisWeek = 0,
    this.totalMinutes = 0,
    this.averageMinutes = 0,
    this.registrations = const [],
    this.workoutsByDay = const [],
    this.topExercises = const [],
    this.muscleGroups = const [],
  });

  /// The day the numbers were loaded for.
  final DateTime today;

  final int totalUsers;
  final int activeUsers;
  final int totalWorkouts;
  final int totalExercises;
  final int newUsersThisWeek;
  final int workoutsThisWeek;
  final int totalMinutes;
  final int averageMinutes;

  // Only the days that had at least one
  final List<DayCount> registrations;
  final List<DayCount> workoutsByDay;

  final List<NameCount> topExercises;
  final List<NameCount> muscleGroups;

  /// The total number of users at the end of each of the last [days] days,
  /// oldest first. It starts at today's total and goes back in time.
  List<DayCount> userGrowth(int days) {
    var total = totalUsers;
    final List<DayCount> growth = [];

    for (int back = 0; back < days; back++) {
      final day = DateTime(today.year, today.month, today.day - back);
      growth.add((day: day, count: total));
      total -= _countOn(registrations, day); // the total of the day before
    }
    return growth.reversed.toList();
  }

  /// The workouts on each of the 7 days from [weekStart], a Saturday.
  List<DayCount> workoutsInWeek(DateTime weekStart) {
    return [
      for (int i = 0; i < 7; i++)
        _dayCount(DateTime(weekStart.year, weekStart.month, weekStart.day + i)),
    ];
  }

  DayCount _dayCount(DateTime day) {
    return (day: day, count: _countOn(workoutsByDay, day));
  }

  int _countOn(List<DayCount> list, DateTime day) {
    for (final item in list) {
      if (item.day == day) return item.count;
    }
    return 0;
  }

  factory AdminStats.fromMap(Map<String, dynamic> map, DateTime today) {
    List<DayCount> days(String key) => [
      for (final row in map[key] as List)
        (day: DateTime.parse(row['day'] as String), count: row['count'] as int),
    ];
    List<NameCount> names(String key) => [
      for (final row in map[key] as List)
        (name: row['name'] as String, count: row['count'] as int),
    ];

    return AdminStats(
      today: today,
      totalUsers: map['total_users'] as int,
      activeUsers: map['active_users'] as int,
      totalWorkouts: map['total_workouts'] as int,
      totalExercises: map['total_exercises'] as int,
      newUsersThisWeek: map['new_users_this_week'] as int,
      workoutsThisWeek: map['workouts_this_week'] as int,
      totalMinutes: map['total_minutes'] as int,
      averageMinutes: (map['average_minutes'] as num).round(),
      registrations: days('registrations'),
      workoutsByDay: days('workouts_by_day'),
      topExercises: names('top_exercises'),
      muscleGroups: names('muscle_groups'),
    );
  }
}
