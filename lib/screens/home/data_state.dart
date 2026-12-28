import 'package:flutter/material.dart';

import '../../core/list_state.dart';

/// Temporary loading and error views, until Member 2 adds state_views.dart.
/// Shows [child] once there is data to show.
class DataState extends StatelessWidget {
  const DataState({
    super.key,
    required this.state,
    required this.onRetry,
    required this.child,
  });

  final ListState<Object?> state;
  final VoidCallback onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Old data stays visible while it reloads
    if (state.items.isNotEmpty) return child;
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = state.error;
    if (error == null) return child; // empty: the child explains it

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(error, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
