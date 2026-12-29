import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final welcomeSeenProvider = NotifierProvider<WelcomeNotifier, bool?>(
  WelcomeNotifier.new,
);

/// Remembers on the phone that the Welcome screen was seen, so it shows once.
/// The state is null until the phone's memory has been read.
class WelcomeNotifier extends Notifier<bool?> {
  static const _key = 'welcome_seen';

  @override
  bool? build() {
    Future.microtask(_load);
    return null;
  }

  Future<void> _load() async {
    var seen = false;
    try {
      final memory = await SharedPreferences.getInstance();
      seen = memory.getBool(_key) ?? false;
    } catch (error) {
      debugPrint('Reading welcome_seen failed: $error');
    }
    if (ref.mounted) state = seen;
  }

  Future<void> markSeen() async {
    state = true;
    try {
      final memory = await SharedPreferences.getInstance();
      await memory.setBool(_key, true);
    } catch (error) {
      debugPrint('Saving welcome_seen failed: $error');
    }
  }
}
