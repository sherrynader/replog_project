import 'package:flutter_riverpod/flutter_riverpod.dart';

final tabIndexProvider = NotifierProvider<TabIndexNotifier, int>(
  TabIndexNotifier.new,
);

/// Holds which of the five bottom tabs is open. 0 is Home.
class TabIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}
