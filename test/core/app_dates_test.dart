import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/app_dates.dart';

void main() {
  // 27 Dec 2026 is a Sunday. Its week is Sat 26 Dec to Fri 1 Jan 2027.
  final now = DateTime(2026, 12, 27, 15, 30);

  test('isToday compares the day and ignores the time', () {
    expect(isToday(DateTime(2026, 12, 27), now: now), true);
    expect(isToday(DateTime(2026, 12, 27, 23, 59), now: now), true);
    expect(isToday(DateTime(2026, 12, 26), now: now), false);
    expect(isToday(DateTime(2025, 12, 27), now: now), false);
  });

  test('isToday uses the real date when now is not given', () {
    expect(isToday(DateTime.now()), true);
  });

  test('every day from Saturday to Friday has the same week start', () {
    for (int day = 26; day <= 32; day++) {
      // Day 32 of December is 1 January
      expect(startOfWeek(DateTime(2026, 12, day)), DateTime(2026, 12, 26));
    }
  });

  test('a new week starts on Saturday, not on Friday', () {
    expect(startOfWeek(DateTime(2026, 12, 25)), DateTime(2026, 12, 19));
    expect(startOfWeek(DateTime(2026, 12, 26)), DateTime(2026, 12, 26));
  });

  test('startOfWeek crosses month and year boundaries', () {
    expect(startOfWeek(DateTime(2026, 12, 2)), DateTime(2026, 11, 28));
    expect(startOfWeek(DateTime(2027, 1, 1)), DateTime(2026, 12, 26));
    expect(startOfWeek(DateTime(2028, 3, 1)), DateTime(2028, 2, 26));
  });

  test('isThisWeek includes Saturday to Friday only', () {
    expect(isThisWeek(DateTime(2026, 12, 25, 23, 59), now: now), false);
    expect(isThisWeek(DateTime(2026, 12, 26), now: now), true);
    expect(isThisWeek(DateTime(2027, 1, 1, 23, 59), now: now), true);
    expect(isThisWeek(DateTime(2027, 1, 2), now: now), false);
  });

  test('groupByWeek puts dates under their Saturday and keeps the order', () {
    final dates = [
      DateTime(2027, 1, 1),
      DateTime(2026, 12, 26),
      DateTime(2026, 12, 22),
    ];

    final weeks = groupByWeek(dates, (date) => date);

    expect(weeks.keys.toList(), [
      DateTime(2026, 12, 26),
      DateTime(2026, 12, 19),
    ]);
    expect(weeks[DateTime(2026, 12, 26)], [dates[0], dates[1]]);
    expect(weeks[DateTime(2026, 12, 19)], [dates[2]]);
  });

  test('groupByWeek returns an empty map for an empty list', () {
    expect(groupByWeek(<DateTime>[], (date) => date), isEmpty);
  });

  test('dates are formatted for the user and for the database', () {
    expect(formatDate(DateTime(2026, 12, 27)), '27 Dec 2026');
    expect(formatDate(DateTime(2027, 1, 5)), '5 Jan 2027');
    expect(toDatabaseDate(DateTime(2027, 1, 5)), '2027-01-05');
  });
}
