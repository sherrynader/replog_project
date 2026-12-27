import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/widgets/progress_ring.dart';

void main() {
  ProgressRing buildRing(double value, double target) {
    return ProgressRing(
      value: value,
      target: target,
      color: Colors.orange,
      trackColor: Colors.blue,
      child: const Text('middle'),
    );
  }

  test('progress is value divided by target', () {
    expect(buildRing(2, 4).progress, 0.5);
  });

  test('progress stays between 0 and 1', () {
    expect(buildRing(6, 4).progress, 1);
    expect(buildRing(-1, 4).progress, 0);
  });

  test('progress is 0 when there is no target', () {
    expect(buildRing(2, 0).progress, 0);
  });

  testWidgets('shows the ring and the content in the middle', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Center(child: buildRing(2, 4))));

    final ring = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(ring.value, 0.5);
    expect(ring.color, Colors.orange);
    expect(ring.backgroundColor, Colors.blue);

    expect(tester.getSize(find.byType(ProgressRing)), const Size(104, 104));
    expect(
      tester.getCenter(find.text('middle')),
      tester.getCenter(find.byType(ProgressRing)),
    );
  });
}
