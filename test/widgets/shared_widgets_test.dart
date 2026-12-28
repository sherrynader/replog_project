import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/widgets/app_button.dart';
import 'package:replog/widgets/app_card.dart';
import 'package:replog/widgets/app_text_field.dart';
import 'package:replog/widgets/confirm_dialog.dart';
import 'package:replog/widgets/state_views.dart';

/// Shows one widget on a plain page.
Future<void> show(WidgetTester tester, Widget child) {
  return tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
}

void main() {
  testWidgets('AppButton can be tapped, but not while loading', (tester) async {
    var taps = 0;
    await show(tester, AppButton(label: 'Save', onPressed: () => taps++));
    await tester.tap(find.text('Save'));
    expect(taps, 1);
    expect(tester.getSize(find.byType(AppButton)), const Size(800, 56));

    await show(
      tester,
      AppButton(label: 'Save', isLoading: true, onPressed: () => taps++),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(AppButton));
    expect(taps, 1);
  });

  testWidgets('AppCard shows its child and can be tapped', (tester) async {
    var taps = 0;
    await show(tester, AppCard(onTap: () => taps++, child: const Text('Card')));
    await tester.tap(find.text('Card'));
    expect(taps, 1);
  });

  testWidgets('AppTextField shows the error from its validator', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await show(
      tester,
      Form(
        key: formKey,
        child: AppTextField(
          label: 'Name',
          controller: controller,
          validator: (value) => value!.isEmpty ? 'Enter a name' : null,
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Enter a name'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Squat');
    expect(formKey.currentState!.validate(), isTrue);
    expect(controller.text, 'Squat');
  });

  testWidgets('ErrorView has a Retry button', (tester) async {
    var retries = 0;
    await show(
      tester,
      ErrorView(message: 'No internet', onRetry: () => retries++),
    );
    expect(find.text('No internet'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('EmptyView fits on a small phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 300);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await show(
      tester,
      const EmptyView(
        icon: Icons.search_off_rounded,
        title: 'No exercises found',
        message: 'Try another name or muscle group.',
      ),
    );
    expect(find.text('No exercises found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the delete question is true only after Delete', (tester) async {
    bool? answer;
    await show(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            answer = await showConfirmDialog(
              context,
              title: 'Delete exercise?',
              message: 'You cannot undo this.',
              confirmLabel: 'Delete',
            );
          },
          child: const Text('Ask'),
        ),
      ),
    );

    // Opens the question, closes it in one way, and returns the answer.
    Future<bool?> askAnd(Future<void> Function() close) async {
      answer = null;
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      await close();
      await tester.pumpAndSettle();
      return answer;
    }

    expect(await askAnd(() => tester.tap(find.text('Delete'))), isTrue);
    expect(await askAnd(() => tester.tap(find.text('Cancel'))), isFalse);
    // The top left corner is outside the dialog.
    expect(await askAnd(() => tester.tapAt(const Offset(5, 5))), isFalse);
  });
}
