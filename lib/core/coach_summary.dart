import '../models/activity.dart';
import '../models/water_log.dart';
import 'app_dates.dart';
import 'goal_progress.dart';
import 'progress_stats.dart';

/// Describes the user's data in a few lines of text, for the AI Coach.
/// It never contains the user's name or email.
/// Tests pass [now] to use a fixed day.
String coachSummary({
  required List<Activity> activities,
  required List<WaterLog> water,
  required List<GoalProgress> goals,
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final twoWeeksAgo = DateTime(today.year, today.month, today.day - 14);
  final waterMl = waterToday([
    for (final log in water) (date: log.logDate, ml: log.amountMl),
  ], now: today);

  final lines = [
    'Today is ${formatDate(today)}. Weeks start on Saturday.',
    'Water today: $waterMl ml.',
    'Goals:',
    if (goals.isEmpty) '- none set',
    for (final item in goals)
      '- ${item.goal.type.label} (${item.goal.type.unit}): ${item.text}',
    'Activities in the last 14 days:',
  ];

  // The list is sorted newest first, so take(20) keeps the latest ones
  final recent = activities
      .where((item) => item.activityDate.isAfter(twoWeeksAgo))
      .take(20);
  if (recent.isEmpty) lines.add('- none');
  for (final item in recent) {
    final distance = item.distanceKm == null ? '' : ', ${item.distanceKm} km';
    lines.add(
      '- ${formatDate(item.activityDate)}: ${item.type.label}, '
      '${item.durationMin} min$distance',
    );
  }

  return lines.join('\n');
}
