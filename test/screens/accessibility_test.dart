import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/app.dart';
import 'package:replog/core/app_router.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/screens/home/sample_data.dart';

/// Flutter's own accessibility checks, run on every screen of Member 5:
/// buttons of 48 by 48 or more, a label on every button and readable text.
void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  Future<void> open(
    WidgetTester tester,
    String path, {
    bool isEmpty = false,
    String? tap,
    // Tall, so that everything on the page is drawn and checked
    Size size = const Size(360, 2400),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    appRouter.go('/');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue(null),
          if (isEmpty) ...[
            sampleWorkoutsProvider.overrideWithValue(const ListState()),
            sampleActivitiesProvider.overrideWithValue(const []),
            sampleWaterProvider.overrideWithValue(const []),
            sampleGoalProvider.overrideWithValue(null),
            sampleTargetWeightProvider.overrideWithValue(null),
          ],
        ],
        child: const MyApp(),
      ),
    );
    if (path != '/') appRouter.push(path);
    await tester.pumpAndSettle();
    if (tap != null) {
      await tester.tap(find.text(tap));
      await tester.pumpAndSettle();
    }
  }

  final screens = <String, Future<void> Function(WidgetTester)>{
    'Home': (tester) => open(tester, '/'),
    'Home, new user': (tester) => open(tester, '/', isEmpty: true),
    'Suggested workout': (tester) => open(tester, '/suggestion'),
    'Progress': (tester) => open(tester, '/progress'),
    'Progress, new user': (tester) => open(tester, '/progress', isEmpty: true),
    'Weight sheet': (tester) => open(tester, '/progress', tap: 'Add weight'),
  };

  const guidelines = <String, AccessibilityGuideline>{
    'tap targets': androidTapTargetGuideline,
    'labels': labeledTapTargetGuideline,
    'contrast': textContrastGuideline,
  };

  for (final screen in screens.entries) {
    for (final guideline in guidelines.entries) {
      testWidgets('${screen.key}: ${guideline.key}', (tester) async {
        final handle = tester.ensureSemantics();
        await screen.value(tester);

        await expectLater(tester, meetsGuideline(guideline.value));
        handle.dispose();
      });
    }
  }

  // 2.0 is the largest text Android offers. Any overflow fails the test.
  for (final path in ['/', '/suggestion', '/progress']) {
    for (final isEmpty in [false, true]) {
      testWidgets('$path fits the largest text (empty: $isEmpty)', (
        tester,
      ) async {
        await open(
          tester,
          path,
          isEmpty: isEmpty,
          size: const Size(320, 640),
          textScale: 2,
        );

        // Scroll to the bottom, so every part gets drawn
        for (var i = 0; i < 25; i++) {
          await tester.dragFrom(const Offset(160, 400), const Offset(0, -250));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), null);
      });
    }
  }
}
