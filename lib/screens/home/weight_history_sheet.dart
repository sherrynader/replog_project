import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../core/app_dates.dart';
import '../../core/progress_stats.dart';
import '../../models/weight_log.dart';
import '../../notifiers/weight_notifier.dart';
import '../../widgets/app_message.dart';
import '../../widgets/confirm_dialog.dart';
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

/// The whole weight history, newest first. A row is swiped left to delete it.
class WeightHistorySheet extends ConsumerStatefulWidget {
  const WeightHistorySheet({super.key, this.canEdit = true});

  final bool canEdit;

  @override
  ConsumerState<WeightHistorySheet> createState() => _WeightHistorySheetState();
}

class _WeightHistorySheetState extends ConsumerState<WeightHistorySheet> {
  /// Swiped rows. A swiped row must leave the list at once.
  final Set<String> _swiped = {};

  /// How often a row came back. A returning row needs a new key, because a
  /// swiped Dismissible cannot be shown again.
  final Map<String, int> _returns = {};

  Future<void> _delete(BuildContext context, WeightLog log) async {
    setState(() => _swiped.add(log.id!));
    final notifier = ref.read(weightLogsProvider.notifier);
    final isDeleted = await notifier.deleteItem(log.id!);
    if (!mounted || !context.mounted) return;

    final error = ref.read(weightLogsProvider).error;
    // A row that could not be deleted comes back
    if (!isDeleted) {
      setState(() {
        _swiped.remove(log.id);
        _returns[log.id!] = (_returns[log.id] ?? 0) + 1;
      });
    }
    showAppMessage(
      context,
      !isDeleted
          ? error ?? 'Could not delete the weight. Please try again.'
          : error == null
          ? 'Weight deleted.'
          : 'Weight deleted, but the list could not reload.',
      isError: !isDeleted || error != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final weights = [
      for (final log in ref.watch(weightLogsProvider).items)
        if (!_swiped.contains(log.id)) log,
    ];

    return FractionallySizedBox(
      heightFactor: 0.75,
      // Its own messenger, so a message shows on the sheet and not behind it
      child: ScaffoldMessenger(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Builder(builder: (context) => _buildList(context, weights)),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<WeightLog> weights) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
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
                  itemBuilder: (_, index) =>
                      _buildSwipeRow(context, weights[index]),
                ),
        ),
      ],
    );
  }

  /// [sheet] outlives the row, so the message can still be shown from it.
  Widget _buildSwipeRow(BuildContext sheet, WeightLog log) {
    // Without internet nothing can be deleted
    if (!widget.canEdit) return _buildRow(sheet, log);

    return Dismissible(
      key: ValueKey('${log.id}-${_returns[log.id] ?? 0}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppColors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_rounded, color: AppColors.surface),
      ),
      // Deleting asks first, as everywhere in the app
      confirmDismiss: (_) => showConfirmDialog(
        sheet,
        title: 'Delete weight?',
        message: 'You cannot undo this.',
        confirmLabel: 'Delete',
      ),
      onDismissed: (_) => _delete(sheet, log),
      child: _buildRow(sheet, log),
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
      onTap: widget.canEdit ? () => Navigator.pop(context, log) : null,
    );
  }
}
