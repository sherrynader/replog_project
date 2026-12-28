import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/screens/home/progress_screen.dart';

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  /// Opens Progress on a phone and scrolls until [text] can be tapped.
  Future<void> openAndTap(WidgetTester tester, String text) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ProgressScreen())),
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

  testWidgets('adds a weight', (tester) async {
    await openAndTap(tester, 'Add weight');
    await save(tester, '61.5');

    expect(find.text('New weight'), findsNothing);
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
  });
}
