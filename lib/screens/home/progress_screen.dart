import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_dates.dart';
import '../../notifiers/weight_notifier.dart';
import 'weight_entry_sheet.dart';

/// Charts and weight history. For now it only lists the weights.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weights = ref.watch(weightLogsProvider).items;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Latest weights, newest first
          for (final log in weights)
            ListTile(
              title: Text('${log.weightKg} kg'),
              subtitle: Text(formatDate(log.logDate)),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (context) => const WeightEntrySheet(),
            ),
            child: const Text('Add weight'),
          ),
        ],
      ),
    );
  }
}
