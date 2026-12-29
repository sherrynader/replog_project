import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_notifier.dart';

final adminTabProvider = NotifierProvider<AdminTabNotifier, int>(
  AdminTabNotifier.new,
);

/// Holds which of the four admin tabs is open. 0 is Dashboard.
class AdminTabNotifier extends Notifier<int> {
  @override
  int build() {
    // Every log in starts on Dashboard again
    ref.watch(currentUserIdProvider);
    return 0;
  }

  void select(int index) => state = index;
}
