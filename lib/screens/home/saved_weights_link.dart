import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../notifiers/weight_notifier.dart';

/// Offered when Home cannot load. Progress is only linked from Home, so the
/// weights saved on the phone must be reachable from here. Empty without any.
class SavedWeightsLink extends ConsumerWidget {
  const SavedWeightsLink({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(weightLogsProvider).items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: TextButton(
        onPressed: () => context.push('/progress'),
        child: const Text('Show saved weights'),
      ),
    );
  }
}
