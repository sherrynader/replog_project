import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final themeModeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new,
);

/// Holds the theme of the app: light or dark. MyApp watches it, so the whole
/// app changes at once. The choice is remembered on the phone.
class ThemeNotifier extends Notifier<ThemeMode> {
  static const _key = 'dark_mode';

  @override
  ThemeMode build() {
    Future.microtask(_load);
    return ThemeMode.light;
  }

  Future<void> _load() async {
    try {
      final memory = await SharedPreferences.getInstance();
      final isDark = memory.getBool(_key) ?? false;
      if (ref.mounted && isDark) state = ThemeMode.dark;
    } catch (error) {
      debugPrint('Reading dark_mode failed: $error');
    }
  }

  Future<void> setDark(bool isDark) async {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
    try {
      final memory = await SharedPreferences.getInstance();
      await memory.setBool(_key, isDark);
    } catch (error) {
      debugPrint('Saving dark_mode failed: $error');
    }
  }
}
