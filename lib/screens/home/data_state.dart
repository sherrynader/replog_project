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
    final error = state.error;
    if (!state.isLoading && error == null) {
      return child; // empty: the child explains it
    }

    return SafeArea(
      child: Stack(
        children: [
          if (Navigator.canPop(context)) const BackButton(),
          Center(
            child: state.isLoading
                ? const CircularProgressIndicator()
                : _buildError(error!),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(error, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    );
  }
}
