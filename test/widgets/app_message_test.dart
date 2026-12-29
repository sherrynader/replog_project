import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/app_theme.dart';
import 'package:replog/widgets/app_message.dart';

void main() {
  setUpAll(() => AppTheme.useGoogleFonts = false);

  Future<void> show(WidgetTester tester, String text, bool isError) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showAppMessage(context, text, isError: isError),
              child: const Text('Show'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();
  }

  testWidgets('success and errors have a different sign', (tester) async {
    await show(tester, 'Saved', false);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await show(tester, 'Failed', true);
    expect(find.text('Saved'), findsNothing); // the new one takes its place
    expect(find.text('Failed'), findsOneWidget);
    expect(find.byIcon(Icons.priority_high_rounded), findsOneWidget);
  });
}
