import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/list_state.dart';
import '../models/weight_log.dart';

final weightLogsProvider =
    NotifierProvider<WeightNotifier, ListState<WeightLog>>(WeightNotifier.new);

/// Holds the user's weight entries, newest first.
class WeightNotifier extends Notifier<ListState<WeightLog>> {
  @override
  ListState<WeightLog> build() {
    // Made-up entries until the weight_logs table is connected.
    // TODO: watch currentUserIdProvider (Member 1) before using real data.
    return ListState(
      items: [
        WeightLog(id: '3', weightKg: 62.5, logDate: DateTime(2026, 12, 26)),
        WeightLog(id: '2', weightKg: 63, logDate: DateTime(2026, 12, 12)),
        WeightLog(id: '1', weightKg: 64, logDate: DateTime(2026, 12, 1)),
      ],
    );
  }
}
