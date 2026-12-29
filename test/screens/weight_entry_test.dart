import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/sample_data.dart';

import 'package:replog/models/weight_log.dart';
import 'package:replog/notifiers/weight_notifier.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/screens/home/progress_screen.dart';
import 'package:replog/screens/home/weight_history_sheet.dart';

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  /// Opens Progress on a phone and scrolls until [text] can be tapped.
  Future<void> openAndTap(WidgetTester tester, String text) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: sampleOverrides(),
        child: const MaterialApp(home: ProgressScreen()),
      ),
    );
    // "Add weight" is fixed at the bottom, the rows need scrolling to
    if (find.text(text).evaluate().isEmpty) {
      await tester.scrollUntilVisible(find.text(text), 200);
    }
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester, String weight) async {
    await tester.enterText(find.byType(TextFormField), weight);
    await tester.tap(find.text('Save weight'));
    await tester.pumpAndSettle();
  }

  testWidgets('starts at the latest weight and steps by 0.5', (tester) async {
    await openAndTap(tester, 'Add weight');
    String typed() {
      return tester
          .widget<EditableText>(find.byType(EditableText))
          .controller
          .text;
    }

    expect(typed(), '62.5');
    await tester.tap(find.byTooltip('Plus 0.5 kg'));
    expect(typed(), '63');
    await tester.tap(find.byTooltip('Minus 0.5 kg'));
    await tester.tap(find.byTooltip('Minus 0.5 kg'));
    expect(typed(), '62');

    await tester.enterText(find.byType(TextFormField), '300');
    await tester.tap(find.byTooltip('Plus 0.5 kg'));
    expect(typed(), '300');
  });

  testWidgets('warns before replacing the same day', (tester) async {
    await openAndTap(tester, 'Add weight');
    expect(find.textContaining('Replaces'), findsNothing);
    await save(tester, '61.5');

    await tester.tap(find.text('Add weight'));
    await tester.pumpAndSettle();
    expect(
      find.text('Replaces the 61.5 kg saved for this day.'),
      findsOneWidget,
    );
  });

  testWidgets('the sheet fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(
      ProviderScope(
        overrides: sampleOverrides(),
        child: const MaterialApp(home: ProgressScreen()),
      ),
    );
    await tester.tap(find.text('Add weight'));
    await tester.pumpAndSettle();
    // The keyboard takes the bottom of the screen
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.pumpAndSettle();

    expect(tester.takeException(), null);
    expect(find.byTooltip('Plus 0.5 kg'), findsOneWidget);
  });

  testWidgets('adds a weight', (tester) async {
    await openAndTap(tester, 'Add weight');
    await save(tester, '61.5');

    expect(find.text('New weight'), findsNothing);
    expect(find.text('Weight saved.'), findsOneWidget);
    // The message sits above the button, not over it
    expect(
      tester.getBottomLeft(find.text('Weight saved.')).dy,
      lessThan(tester.getTopLeft(find.text('Add weight')).dy),
    );
    await tester.scrollUntilVisible(find.text('61.5 kg'), 200);
  });

  testWidgets('keeps the sheet open for a wrong weight', (tester) async {
    await openAndTap(tester, 'Add weight');
    await save(tester, '10');

    expect(find.text('Weight must be from 30 to 300 kg.'), findsOneWidget);
    expect(find.text('New weight'), findsOneWidget);
  });

  testWidgets('edits a weight', (tester) async {
    await openAndTap(tester, '62.5 kg');
    expect(find.text('Edit weight'), findsOneWidget);
    await save(tester, '60');

    expect(find.text('60 kg'), findsOneWidget);
    expect(find.text('62.5 kg'), findsNothing);
  });

  testWidgets('deletes only after confirming', (tester) async {
    await openAndTap(tester, '62.5 kg');

    await tester.tap(find.text('Delete weight'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Edit weight'), findsOneWidget);

    await tester.tap(find.text('Delete weight'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Edit weight'), findsNothing);
    expect(find.text('62.5 kg'), findsNothing);
    expect(find.text('Weight deleted.'), findsOneWidget);
  });

  testWidgets('says when a reload fails behind the old weights', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: sampleOverrides(),
        child: const MaterialApp(home: ProgressScreen()),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ProgressScreen)),
    );
    final notifier = container.read(weightLogsProvider.notifier);

    (notifier as SampleWeightNotifier).failReload('Could not load.');
    await tester.pumpAndSettle();

    expect(find.text('Could not load.'), findsOneWidget);
    // The weights stay on screen
    await tester.scrollUntilVisible(find.text('62.5 kg'), 200);
  });

  /// Opens Progress with [days] weights and taps "See all".
  Future<void> openHistory(WidgetTester tester, int days) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: sampleOverrides(),
        child: const MaterialApp(home: ProgressScreen()),
      ),
    );
    await tester.pumpAndSettle();
    final notifier = ProviderScope.containerOf(
      tester.element(find.byType(ProgressScreen)),
    ).read(weightLogsProvider.notifier);
    for (var i = 1; i <= days - 3; i++) {
      await notifier.addItem(
        WeightLog(weightKg: 70, logDate: DateTime(2026, 11, 1 - i)),
      );
    }
    await tester.pumpAndSettle();
    final button = find.text('See all $days');
    await tester.scrollUntilVisible(button, 200);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('See all opens the history, building only what shows', (
    tester,
  ) async {
    await openHistory(tester, 200);

    expect(find.text('Weight history'), findsOneWidget);
    // 200 weights, but only the rows near the screen exist
    final rows = find.byType(ListTile).evaluate().length;
    expect(rows, greaterThan(3));
    expect(rows, lessThan(30));
  });

  testWidgets('a weight tapped in the history opens for editing', (
    tester,
  ) async {
    await openHistory(tester, 6);

    await tester.tap(find.widgetWithText(ListTile, '26 Dec 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Weight history'), findsNothing);
    expect(find.text('Edit weight'), findsOneWidget);

    await save(tester, '60');
    expect(find.text('Weight saved.'), findsOneWidget);
  });

  /// Swipes the row of [date] left and answers the question with [answer].
  Future<void> swipe(WidgetTester tester, String date, String answer) async {
    await tester.drag(
      find.widgetWithText(ListTile, date),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(answer));
    await tester.pumpAndSettle();
  }

  testWidgets('a swiped weight is deleted only after confirming', (
    tester,
  ) async {
    await openHistory(tester, 6);
    final row = find.widgetWithText(ListTile, '26 Dec 2026');

    await swipe(tester, '26 Dec 2026', 'Cancel');
    expect(row, findsOneWidget);

    await swipe(tester, '26 Dec 2026', 'Delete');
    expect(row, findsNothing);
    // Shown once, on the sheet itself
    expect(find.text('Weight deleted.'), findsOneWidget);
    expect(find.text('Weight history'), findsOneWidget);
  });

  testWidgets('a weight that cannot be deleted comes back', (tester) async {
    await openHistory(tester, 6);
    final notifier = ProviderScope.containerOf(
      tester.element(find.byType(ProgressScreen)),
    ).read(weightLogsProvider.notifier);
    (notifier as SampleWeightNotifier).failsToDelete = true;

    await swipe(tester, '26 Dec 2026', 'Delete');

    expect(find.widgetWithText(ListTile, '26 Dec 2026'), findsOneWidget);
    expect(find.text('Could not delete.'), findsOneWidget);
  });

  testWidgets('without internet, rows cannot be swiped', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: sampleOverrides(),
        child: const MaterialApp(
          home: Scaffold(body: WeightHistorySheet(canEdit: false)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsNWidgets(3));
    expect(find.byType(Dismissible), findsNothing);
  });
}
