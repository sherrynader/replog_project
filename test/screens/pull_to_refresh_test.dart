import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/activity.dart';
import 'package:replog/notifiers/activities_notifier.dart';
import 'package:replog/screens/home/home_screen.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/screens/home/progress_screen.dart';

import '../helpers/sample_data.dart';

/// Has no activities, and reloads only when the test says so.
class SlowActivities extends ActivitiesNotifier {
  int loads = 0;
  Completer<String?> _answer = Completer();

  @override
  ListState<Activity> build() => const ListState();

  @override
  Future<void> load() async {
    loads++;
    _answer = Completer();
    state = const ListState(isLoading: true);
    final error = await _answer.future;
    state = ListState(error: error);
  }

  /// Ends the reload, with [error] when it failed.
  void finish([String? error]) => _answer.complete(error);
}

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  Future<SlowActivities> open(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final activities = SlowActivities();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...sampleOverrides(withActivities: false),
          activitiesProvider.overrideWith(() => activities),
        ],
        child: MaterialApp(home: screen),
      ),
    );
    await tester.pumpAndSettle();
    return activities;
  }

  /// Pulls the page down from its top and waits until it is loading.
  Future<void> pull(WidgetTester tester) async {
    await tester.flingFrom(const Offset(180, 300), const Offset(0, 400), 1000);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  const screens = {
    'Home': (HomeScreen(), 'Suggested for you'),
    'Progress': (ProgressScreen(), 'Add weight'),
  };

  for (final entry in screens.entries) {
    final (screen, text) = entry.value;

    testWidgets('pulling ${entry.key} reloads and keeps the page', (
      tester,
    ) async {
      final activities = await open(tester, screen);

      await pull(tester);
      expect(activities.loads, 1);
      // The empty list is loading, and the page is still there
      expect(find.text(text), findsOneWidget);

      activities.finish();
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a pull on ${entry.key} gives up after 10 seconds', (
      tester,
    ) async {
      final activities = await open(tester, screen);

      await pull(tester);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      // No answer ever comes
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(find.text(text), findsOneWidget);
      expect(
        find.text('Could not refresh. Check your internet.'),
        findsOneWidget,
      );
      activities.finish();
    });

    testWidgets('a failed pull on ${entry.key} keeps the page and says so', (
      tester,
    ) async {
      final activities = await open(tester, screen);

      await pull(tester);
      activities.finish('No internet.');
      await tester.pumpAndSettle();

      expect(find.text(text), findsOneWidget);
      expect(
        find.text('Could not refresh. Check your internet.'),
        findsOneWidget,
      );
    });
  }
}
