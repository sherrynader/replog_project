import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the user trains: 'gym' or 'home'.
final equipmentProvider = NotifierProvider<EquipmentNotifier, String>(
  EquipmentNotifier.new,
);

/// Remembers on the phone where the user trains, for the suggested workout.
class EquipmentNotifier extends Notifier<String> {
  static const _key = 'training_place';

  // A tap made while the phone is still being read must win
  bool _hasChosen = false;

  @override
  String build() {
    Future.microtask(_load);
    return 'gym';
  }

  Future<void> _load() async {
    try {
      final memory = await SharedPreferences.getInstance();
      final saved = memory.getString(_key);
      if (saved != null && !_hasChosen && ref.mounted) state = saved;
    } catch (error) {
      debugPrint('Reading training_place failed: $error');
    }
  }

  Future<void> choose(String place) async {
    _hasChosen = true;
    state = place;
    try {
      final memory = await SharedPreferences.getInstance();
      await memory.setString(_key, place);
    } catch (error) {
      debugPrint('Saving training_place failed: $error');
    }
  }
}
