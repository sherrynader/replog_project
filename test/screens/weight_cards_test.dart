import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/models/weight_log.dart';
import 'package:replog/widgets/target_weight_card.dart';
import 'package:replog/widgets/weight_chart.dart';
import 'package:replog/widgets/weight_trend_card.dart';

WeightLog log(int month, int day, double kg) {
  return WeightLog(
    id: '$month-$day',
    weightKg: kg,
    logDate: DateTime(2026, month, day),
  );
}

void main() {
  Future<void> pump(WidgetTester tester, Widget card) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: card)),
      ),
    );
  }

  testWidgets('places a dot by date and weight', (tester) async {
    await pump(
      tester,
      WeightTrendCard(
        weights: [log(12, 21, 60), log(12, 11, 62), log(12, 1, 64)],
      ),
    );

    Offset dot(String id) {
      return tester.getCenter(find.byKey(ValueKey('weight-$id')));
    }

    // Later is further right, and heavier is higher up
    expect(dot('12-11').dx, closeTo((dot('12-1').dx + dot('12-21').dx) / 2, 1));
    expect(dot('12-1').dy, lessThan(dot('12-11').dy));
    expect(dot('12-11').dy, lessThan(dot('12-21').dy));
    expect(find.text('64 kg highest'), findsOneWidget);
    expect(find.text('60 kg lowest'), findsOneWidget);
  });

  testWidgets('draws only the last 90 days', (tester) async {
    final shown = WeightChart.shownFrom([
      log(12, 20, 60),
      log(12, 1, 61),
      log(1, 1, 90),
    ]);

    expect(shown.map((item) => item.weightKg), [61, 60]);
  });

  testWidgets('shows the way to the target', (tester) async {
    await pump(
      tester,
      TargetWeightCard(
        weights: [log(12, 21, 62.5), log(12, 1, 64)],
        target: 58,
        onSetTarget: () {},
      ),
    );

    expect(find.text('4.5 kg to go to 58 kg'), findsOneWidget);
    expect(find.text('Started at 64 kg'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.25);
  });

  testWidgets('offers to set a target when there is none', (tester) async {
    var taps = 0;
    await pump(
      tester,
      TargetWeightCard(
        weights: [log(12, 1, 64)],
        target: null,
        onSetTarget: () => taps++,
      ),
    );

    await tester.tap(find.text('Set a target weight'));
    expect(taps, 1);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('needs two entries for a chart', (tester) async {
    await pump(tester, const WeightTrendCard(weights: []));
    expect(find.text('Add a weight to see your trend.'), findsOneWidget);

    await pump(tester, WeightTrendCard(weights: [log(12, 1, 64)]));
    expect(find.byType(WeightChart), findsNothing);
    expect(find.text('Add another weight to see a chart.'), findsOneWidget);
  });
}
