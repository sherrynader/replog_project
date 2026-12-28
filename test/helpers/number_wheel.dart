import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

/// Opens the wheel by tapping [field], then scrolls it like a finger.
/// A positive number of [steps] goes to higher numbers.
Future<void> openAndScroll(WidgetTester tester, Finder field, int steps) async {
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.tap(field);
  await tester.pumpAndSettle();
  // One number is 56 high
  await tester.drag(find.byType(CupertinoPicker), Offset(0, -56.0 * steps));
  await tester.pumpAndSettle();
}

/// Scrolls the wheel of [field] and confirms it.
Future<void> pickNumber(WidgetTester tester, Finder field, int steps) async {
  await openAndScroll(tester, field, steps);
  await tester.tap(find.text('Done'));
  await tester.pumpAndSettle();
}
