import 'dart:async';

import 'package:replog/core/app_theme.dart';
import 'package:replog/notifiers/weather_notifier.dart';

/// Flutter runs this before every test file. Tests cannot use
/// the internet for the fonts and the weather.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  AppTheme.useGoogleFonts = false;
  WeatherNotifier.useInternet = false;
  await testMain();
}
