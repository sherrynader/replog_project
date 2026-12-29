import 'package:flutter/material.dart';

import '../../core/list_state.dart';
import '../../widgets/state_views.dart';

/// Picks what a screen shows: the shared loading view, the shared error view
/// with Retry, or [child] once there is data to show.
class DataState extends StatelessWidget {
  const DataState({
    super.key,
    required this.state,
    required this.onRetry,
    required this.child,
    this.errorAction,
  });

  final ListState<Object?> state;
  final VoidCallback onRetry;
  final Widget child;

  /// Something else to offer under the error, or null.
  final Widget? errorAction;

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
          state.isLoading
              ? const LoadingView()
              : ErrorView(message: error!, onRetry: onRetry),
          if (!state.isLoading && errorAction != null)
            Align(alignment: Alignment.bottomCenter, child: errorAction),
          // Screens opened from Home still need a way back
          if (Navigator.canPop(context)) const BackButton(),
        ],
      ),
    );
  }
}
