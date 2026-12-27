import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/widgets/number_card.dart';

void main() {
  Widget buildApp(Widget card, {double width = 167}) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(width: width, child: card),
        ),
      ),
    );
  }

  testWidgets('shows only the number and label by default', (tester) async {
    await tester.pumpWidget(
      buildApp(
        const NumberCard(number: '2', label: 'this week', color: Colors.white),
      ),
    );

    expect(find.text('2'), findsOneWidget);
    expect(find.text('this week'), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('shows the unit, icon and child when given', (tester) async {
    await tester.pumpWidget(
      buildApp(
        const NumberCard(
          number: '87',
          label: 'Active',
          color: Colors.white,
          unit: 'min',
          icon: Icons.bolt_rounded,
          child: Text('extra'),
        ),
      ),
    );

    expect(find.text('min'), findsOneWidget);
    expect(find.byIcon(Icons.bolt_rounded), findsOneWidget);
    expect(find.text('extra'), findsOneWidget);
  });

  testWidgets('a long number does not overflow a narrow card', (tester) async {
    await tester.pumpWidget(
      buildApp(
        const NumberCard(
          number: '1,250,000',
          label: 'Water',
          color: Colors.white,
          unit: 'ml',
        ),
        width: 110,
      ),
    );

    // An overflow would be reported here as an exception
    expect(tester.takeException(), null);
  });
}
