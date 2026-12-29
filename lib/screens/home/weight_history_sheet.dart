import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_dates.dart';
import '../../core/progress_stats.dart';
import '../../models/weight_log.dart';
import '../../notifiers/weight_notifier.dart';
import 'home_theme.dart';
import 'weight_entry_sheet.dart';

/// Opens every saved weight. A tapped one opens for editing, unless [canEdit]
/// is false, as it is without internet.
Future<void> showWeightHistorySheet(
  BuildContext context, {
  bool canEdit = true,
}) async {
  final tapped = await showModalBottomSheet<WeightLog>(
    context: context,
    isScrollControlled: true, // lets the sheet be taller than half
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    builder: (context) =>
        HomeTheme(child: WeightHistorySheet(canEdit: canEdit)),
  );
  // Edited after this sheet closed, so the message about it is not hidden
  if (tapped != null && context.mounted) {
    await showWeightEntrySheet(context, tapped);
  }
}

/// The whole weight history, newest first.
class WeightHistorySheet extends ConsumerWidget {
  const WeightHistorySheet({super.key, this.canEdit = true});

  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weights = ref.watch(weightLogsProvider).items;
    final textTheme = Theme.of(context).textTheme;

    return FractionallySizedBox(
      heightFactor: 0.75,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text('Weight history', style: textTheme.titleLarge),
          ),
          Expanded(
            child: weights.isEmpty
                ? const Center(child: Text('Add your first weight.'))
                // Builds only the rows on screen, however long the history is
                : ListView.builder(
                    itemCount: weights.length,
                    itemBuilder: (context, index) =>
                        _buildRow(context, weights[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, WeightLog log) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      title: Text(formatDate(log.logDate)),
      trailing: Text(
        '${formatKg(log.weightKg)} kg',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      onTap: canEdit ? () => Navigator.pop(context, log) : null,
    );
  }
}
