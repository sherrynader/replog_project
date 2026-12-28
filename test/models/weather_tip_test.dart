import 'package:flutter_test/flutter_test.dart';
import 'package:replog/models/weather_tip.dart';

void main() {
  test('reads the answer from Open-Meteo', () {
    final tip = WeatherTip.fromMap({
      'current': {'time': '2026-12-28T14:00', 'temperature_2m': 21.8},
    });
    expect(tip.text, '22°C, good for a walk');
  });

  test('the advice changes with the temperature', () {
    expect(WeatherTip.adviceFor(11), 'wear a jacket outside');
    expect(WeatherTip.adviceFor(12), 'good for a walk');
    expect(WeatherTip.adviceFor(28), 'good for a walk');
    expect(WeatherTip.adviceFor(29), 'take water with you');
    expect(WeatherTip.adviceFor(36), 'better to train indoors');
  });
}
