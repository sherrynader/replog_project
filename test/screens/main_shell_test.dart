import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/app.dart';
import 'package:replog/core/app_router.dart';

void main() {
  /// ProviderScope is added here because main.dart does not have it yet.
  Future<void> pumpApp(WidgetTester tester) async {
    appRouter.go('/');
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  testWidgets('each bottom tab opens its screen', (tester) async {
    await pumpApp(tester);
    expect(find.text('Suggested workout'), findsOneWidget);

    await tester.tap(tab('Workouts'));
    await tester.pumpAndSettle();
    expect(find.text('Workouts: Member 3'), findsOneWidget);

    await tester.tap(tab('Exercises'));
    await tester.pumpAndSettle();
    expect(find.text('Exercises: Member 2'), findsOneWidget);

    await tester.tap(tab('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Activity: Member 4'), findsOneWidget);

    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile: Member 1'), findsOneWidget);

    await tester.tap(tab('Home'));
    await tester.pumpAndSettle();
    expect(find.text('See progress'), findsOneWidget);
  });

  testWidgets('Home opens progress and the weight sheet', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('See progress'));
    await tester.pumpAndSettle();
    expect(find.text('62.5 kg'), findsOneWidget);

    await tester.tap(find.text('Add weight'));
    await tester.pumpAndSettle();
    expect(find.text('Weight entry'), findsOneWidget);
  });

  testWidgets('Home opens the suggested workout', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Suggested workout'));
    await tester.pumpAndSettle();
    expect(find.text('No suggestion yet'), findsOneWidget);
  });

  testWidgets('every route in the plan opens', (tester) async {
    await pumpApp(tester);
    const paths = [
      '/register',
      '/profile/edit',
      '/exercises/details',
      '/exercises/form',
      '/exercises/picker',
      '/workouts/details',
      '/workouts/form',
      '/activity/form',
      '/goals',
      '/goals/form',
      '/progress',
      '/suggestion',
    ];

    for (final path in paths) {
      appRouter.go(path);
      await tester.pumpAndSettle();
      expect(find.text('Page Not Found'), findsNothing, reason: path);
      expect(tester.takeException(), null, reason: path);
    }
  });
}
