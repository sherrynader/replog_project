import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/screens/home/progress_screen.dart';
import 'package:replog/screens/home/sample_data.dart';
import 'package:replog/widgets/muscle_balance_card.dart';
import 'package:replog/widgets/muscle_radar.dart';
import 'package:replog/widgets/week_bar_chart.dart';

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  Future<void> pump(
    WidgetTester tester, {
    int? goal = 4,
    Size size = const Size(360, 2400),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sampleGoalProvider.overrideWithValue(goal)],
        child: const MaterialApp(home: HomeTheme(child: ProgressScreen())),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Opens the cards kept behind "More detail".
  Future<void> openDetail(WidgetTester tester) async {
    await tester.scrollUntilVisible(find.text('More detail'), 150);
    await tester.ensureVisible(find.text('More detail'));
    await tester.pump();
    await tester.tap(find.text('More detail'));
    await tester.pumpAndSettle();
  }

  testWidgets('keeps the extra cards back until asked', (tester) async {
    await pump(tester);
    expect(find.text('Personal records'), findsNothing);
    expect(find.byType(MuscleRadar), findsNothing);

    await openDetail(tester);
    expect(find.text('Personal records'), findsOneWidget);
    expect(find.byType(MuscleRadar), findsOneWidget);
  });

  testWidgets('draws the goal line only when there is a goal', (tester) async {
    await pump(tester);
    expect(find.text('Workouts per week. Line: goal of 4'), findsOneWidget);
    expect(tester.widget<WeekBarChart>(find.byType(WeekBarChart)).goal, 4);

    await tester.pumpWidget(const SizedBox());
    await pump(tester, goal: null);
    expect(find.text('Workouts per week'), findsOneWidget);
  });

  testWidgets('tapping a bar shows that week', (tester) async {
    await pump(tester);
    final current = find.textContaining('Week of');
    final before = tester.widget<Text>(current).data;

    // The first bar is five weeks ago, with nothing in it
    await tester.tap(
      find
          .descendant(
            of: find.byType(WeekBarChart),
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pumpAndSettle();

    final after = tester.widget<Text>(current).data!;
    expect(after, isNot(before));
    expect(after, endsWith('0 workouts, 0 min'));
  });

  testWidgets('lists records with their date', (tester) async {
    await pump(tester);
    await openDetail(tester);

    expect(find.text('Personal records'), findsOneWidget);
    expect(find.text('Bench press'), findsWidgets);
    // Nothing in the sample beats an earlier lift
    expect(find.text('New'), findsNothing);
  });

  testWidgets('long lists show three rows until "See all"', (tester) async {
    await pump(tester);
    await openDetail(tester);
    // The sample has five exercises with weights
    expect(find.text('See all 5'), findsOneWidget);
    expect(find.text('30 kg'), findsNWidgets(3));

    await tester.ensureVisible(find.text('See all 5'));
    await tester.pump();
    await tester.tap(find.text('See all 5'));
    await tester.pumpAndSettle();
    expect(find.text('30 kg'), findsNWidgets(5));

    await tester.ensureVisible(find.text('Show less'));
    await tester.pump();
    await tester.tap(find.text('Show less'));
    await tester.pumpAndSettle();
    expect(find.text('30 kg'), findsNWidgets(3));
  });

  testWidgets('the radar puts each dot as far out as its sets', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MuscleBalanceCard(sets: {'chest': 20, 'back': 10}),
        ),
      ),
    );

    final centre = tester.getCenter(find.byType(MuscleRadar));
    double distance(String muscle) {
      final dot = find.byKey(ValueKey('dot-$muscle'));
      return (tester.getCenter(dot) - centre).distance;
    }

    final side = tester.getSize(find.byType(MuscleRadar)).width;
    final radius = side / 2 - 56;
    expect(distance('chest'), closeTo(radius, 0.1)); // the most sets
    expect(distance('back'), closeTo(radius / 2, 0.1));
    expect(distance('legs'), closeTo(0, 0.1));
    expect(find.text('Sets in 30 days. Outer ring: 20'), findsOneWidget);
  });

  testWidgets('the radar asks for a workout when there is nothing', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MuscleBalanceCard(sets: {}))),
    );

    expect(find.byType(MuscleRadar), findsNothing);
    expect(find.text('Record a workout to see your balance.'), findsOneWidget);
  });

  testWidgets('the whole page fits a small phone with large text', (
    tester,
  ) async {
    await pump(tester, size: const Size(320, 640), textScale: 1.3);

    await tester.scrollUntilVisible(find.text('Target weight'), 150);
    expect(tester.takeException(), null);
    await openDetail(tester);
    await tester.scrollUntilVisible(find.byType(MuscleRadar), 150);
    expect(tester.takeException(), null);
    await tester.scrollUntilVisible(find.text('Personal records'), 150);
    expect(tester.takeException(), null);
  });

  testWidgets('a large goal still fits a small phone with large text', (
    tester,
  ) async {
    await pump(tester, goal: 14, size: const Size(320, 640), textScale: 1.3);

    expect(tester.takeException(), null);
  });
}
