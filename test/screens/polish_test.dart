import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/progress_stats.dart';
import 'package:replog/widgets/status_bar_color.dart';

void main() {
  test('one minute is not written as 1 minutes', () {
    final week = DateTime(2026, 12, 26);
    WeekStats stats(int minutes) =>
        WeekStats(weekStart: week, workoutCount: 1, minutes: minutes);

    expect(
      weekSummary([stats(0), stats(1)], null),
      '1 workout and 1 active minute this week. '
      '1 more minute than last week.',
    );
  });

  testWidgets('the status bar gets a colour only after scrolling', (
    tester,
  ) async {
    final strip = find.byWidgetPredicate(
      (widget) => widget is Container && widget.color == Colors.blue,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(padding: EdgeInsets.only(top: 40)),
          child: StatusBarColor(
            color: Colors.blue,
            child: ListView(children: const [SizedBox(height: 2000)]),
          ),
        ),
      ),
    );
    expect(strip, findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getSize(strip).height, 40);

    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(strip, findsNothing);
  });
}
