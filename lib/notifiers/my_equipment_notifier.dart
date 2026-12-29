import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/equipment_rules.dart';
import 'equipment_notifier.dart';

/// The equipment the user has where they train now.
final myEquipmentProvider = NotifierProvider<MyEquipmentNotifier, Set<String>>(
  MyEquipmentNotifier.new,
);

/// Remembers the equipment on the phone, with one list for the gym and one
/// for home. Changing the place opens the list of that place.
class MyEquipmentNotifier extends Notifier<Set<String>> {
  // A tap made while the phone is still being read must win
  bool _hasChosen = false;

  @override
  Set<String> build() {
    final place = ref.watch(equipmentProvider);
    _hasChosen = false;
    Future.microtask(() => _load(place));
    // Until the user chooses: everything at the gym, only dumbbells at home
    return place == 'gym' ? equipmentNames.keys.toSet() : {'dumbbell'};
  }

  String _key(String place) => 'equipment_$place';

  Future<void> _load(String place) async {
    try {
      final memory = await SharedPreferences.getInstance();
      final saved = memory.getStringList(_key(place));
      if (saved == null || _hasChosen || !ref.mounted) return;
      if (ref.read(equipmentProvider) == place) state = saved.toSet();
    } catch (error) {
      debugPrint('Reading the equipment failed: $error');
    }
  }

  /// Adds [item], or takes it away when it was chosen already.
  Future<void> toggle(String item) async {
    _hasChosen = true;
    state = state.contains(item) ? state.difference({item}) : {...state, item};
    try {
      final place = ref.read(equipmentProvider);
      final chosen = state.toList();
      final memory = await SharedPreferences.getInstance();
      await memory.setStringList(_key(place), chosen);
    } catch (error) {
      debugPrint('Saving the equipment failed: $error');
    }
  }
}
