/// Today's temperature with one line of advice for the Home card.
class WeatherTip {
  const WeatherTip({required this.temperature, required this.advice});

  final int temperature;
  final String advice;

  /// The line on the card, such as "22°C, good for a walk".
  String get text => '$temperature°C, $advice';

  /// Reads the answer from Open-Meteo:
  /// {"current": {"temperature_2m": 21.8, ...}, ...}
  factory WeatherTip.fromMap(Map<String, dynamic> map) {
    final current = map['current'] as Map<String, dynamic>;
    final temperature = (current['temperature_2m'] as num).round();
    return WeatherTip(temperature: temperature, advice: adviceFor(temperature));
  }

  /// Turns a temperature into advice with simple rules.
  static String adviceFor(int temperature) {
    if (temperature < 12) return 'wear a jacket outside';
    if (temperature <= 28) return 'good for a walk';
    if (temperature <= 35) return 'take water with you';
    return 'better to train indoors';
  }
}
