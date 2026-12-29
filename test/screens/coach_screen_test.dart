import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/app.dart';
import 'package:replog/core/app_router.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/chat_message.dart';
import 'package:replog/notifiers/coach_notifier.dart';
import 'package:replog/screens/coach/coach_screen.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/logged_in.dart';
import '../helpers/sample_data.dart';

/// Answers without the internet.
class FakeCoach extends CoachNotifier {
  bool shouldFail = false;

  @override
  Future<bool> ask(String question) async {
    if (shouldFail) {
      state = ListState(items: state.items, error: 'The coach is busy.');
      return false;
    }
    state = ListState(
      items: [
        ...state.items,
        ChatMessage(text: question, isUser: true),
        ChatMessage(text: 'You walked a lot. ' * 12, isUser: false),
      ],
    );
    return true;
  }
}

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  late FakeCoach coach;

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    bool isDark = false,
  }) async {
    SharedPreferences.setMockInitialValues({'dark_mode': isDark});
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    coach = FakeCoach();
    appRouter.go('/');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...loggedIn,
          ...sampleOverrides(withUser: false),
          coachProvider.overrideWith(() => coach),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Activity'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Ask the AI Coach'),
      100,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ask the AI Coach'));
    await tester.pumpAndSettle();
  }

  testWidgets('asks a question and shows the answer', (tester) async {
    await open(tester);
    expect(find.text('Ask your coach'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'How am I doing?');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    expect(find.text('How am I doing?'), findsOneWidget);
    expect(find.textContaining('You walked a lot.'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
  });

  testWidgets('a failure shows why and keeps the question', (tester) async {
    await open(tester);
    coach.shouldFail = true;
    await tester.enterText(find.byType(TextField), 'How am I doing?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.text('The coach is busy.'), findsOneWidget);
    expect(find.text('How am I doing?'), findsOneWidget);
  });

  testWidgets('is easy to read in dark mode', (tester) async {
    await open(tester, isDark: true);
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    await tester.enterText(find.byType(TextField), 'How am I doing?');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    final screen = tester.element(find.byType(CoachScreen));
    expect(Theme.of(screen).brightness, Brightness.dark);
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    // The card on the Activity tab
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });

  testWidgets('is accessible and fits with large text', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, textScale: 2);
    await tester.enterText(find.byType(TextField), 'How am I doing?');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), null);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
