import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather_tip.dart';

final weatherTipProvider = NotifierProvider<WeatherNotifier, WeatherTip?>(
  WeatherNotifier.new,
);

/// Gets today's temperature in Cairo from Open-Meteo, which needs no key.
/// The state stays null when it fails, so the card on Home hides itself.
class WeatherNotifier extends Notifier<WeatherTip?> {
  /// Tests turn this off, because they cannot use the internet.
  static bool useInternet = true;

  // Tests replace this with a Dio that gives a made-up answer.
  @protected
  Dio get dio => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  @override
  WeatherTip? build() {
    if (useInternet) Future.microtask(load);
    return null;
  }

  Future<void> load() async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          // Cairo
          'latitude': 30.04,
          'longitude': 31.24,
          'current': 'temperature_2m',
        },
      );
      if (ref.mounted) state = WeatherTip.fromMap(response.data!);
    } catch (error) {
      debugPrint('Loading the weather failed: $error');
    }
  }
}
