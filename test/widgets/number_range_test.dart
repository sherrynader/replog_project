import 'package:flutter_test/flutter_test.dart';
import 'package:replog/widgets/number_wheel_picker.dart';

void main() {
  test('the ranges start and end at the right numbers', () {
    for (final (range, min, max) in [
      (durationRange, 1, 300),
      (setsRange, 1, 30),
      (repsRange, 1, 100),
      (weightRange, 0, 300),
    ]) {
      expect(range.numberAt(0), min);
      expect(range.numberAt(range.count - 1), max);
      expect(range.numberAt(range.indexOf(range.initial)), range.initial);
    }
  });

  test('weights go up by half a kilo', () {
    for (final weight in [2.5, 7.5, 12.5]) {
      expect(weightRange.numberAt(weightRange.indexOf(weight)), weight);
    }
  });

  test('a number that is not on the wheel gives the closest one', () {
    expect(durationRange.numberAt(durationRange.indexOf(0)), 1);
    expect(weightRange.numberAt(weightRange.indexOf(32.2)), 32);
    expect(weightRange.numberAt(weightRange.indexOf(9999)), 300);
  });
}
