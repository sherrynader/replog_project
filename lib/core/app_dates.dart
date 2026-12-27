// Date helpers shared by the whole team. Weeks start on Saturday.

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// True when [date] is today. Tests pass [now] to use a fixed day.
bool isToday(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  return date.year == today.year &&
      date.month == today.month &&
      date.day == today.day;
}

/// True when [date] is in the current Saturday to Friday week.
bool isThisWeek(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  return startOfWeek(date) == startOfWeek(today);
}

/// Returns the Saturday that starts the week of [date], at midnight.
DateTime startOfWeek(DateTime date) {
  // Dart counts Monday as 1 and Sunday as 7, so Saturday is 6.
  // This gives Saturday 0, Sunday 1, Monday 2 ... Friday 6.
  final daysSinceSaturday = (date.weekday + 1) % 7;

  // DateTime moves to the previous month or year by itself when needed.
  return DateTime(date.year, date.month, date.day - daysSinceSaturday);
}

/// Groups [items] by week. Each key is the Saturday that starts the week.
/// [getDate] tells the function which date to use for each item.
/// The items and weeks keep the order they already had in the list.
Map<DateTime, List<T>> groupByWeek<T>(
  List<T> items,
  DateTime Function(T item) getDate,
) {
  final Map<DateTime, List<T>> weeks = {};

  for (final item in items) {
    final weekStart = startOfWeek(getDate(item));

    if (weeks[weekStart] == null) {
      weeks[weekStart] = [];
    }
    weeks[weekStart]!.add(item);
  }

  return weeks;
}

/// Formats a date for the user, such as 27 Dec 2026.
String formatDate(DateTime date) {
  return '${date.day} ${_monthNames[date.month - 1]} ${date.year}';
}

/// Formats a date for a Supabase date column, such as 2026-12-27.
String toDatabaseDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
