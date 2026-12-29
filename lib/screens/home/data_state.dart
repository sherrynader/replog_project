import 'package:flutter/material.dart';

import '../../core/list_state.dart';
import '../../widgets/state_views.dart';

/// Picks what a screen shows: the shared loading view, the shared error view
/// with Retry, or [child] once there is data to show. After that, [child]
/// stays while the lists load again, so a refresh never clears the screen.
class DataState extends StatefulWidget {
  const DataState({
    super.key,
    required this.state,
    required this.onRetry,
    required this.child,
    this.errorAction,
    this.fallback,
  });

  final ListState<Object?> state;
  final VoidCallback onRetry;
  final Widget child;

  /// Something else to offer under the error, or null.
  final Widget? errorAction;

  /// Shown in place of the error view, or null.
  final Widget? fallback;

  @override
  State<DataState> createState() => _DataStateState();
}

class _DataStateState extends State<DataState> {
  bool _hasShown = false; // only remembered while the screen is open

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final error = state.error;
    // Empty counts as data: the child explains it
    final isReady = !state.isLoading && error == null;
    if (_hasShown || state.items.isNotEmpty || isReady) {
      _hasShown = true;
      return widget.child;
    }

    final fallback = widget.fallback;
    if (error != null && fallback != null) return fallback;

    return SafeArea(
      child: Stack(
        children: [
          state.isLoading
              ? const LoadingView()
              : ErrorView(message: error!, onRetry: widget.onRetry),
          if (!state.isLoading && widget.errorAction != null)
            Align(alignment: Alignment.bottomCenter, child: widget.errorAction),
          // Screens opened from Home still need a way back
          if (Navigator.canPop(context)) const BackButton(),
        ],
      ),
    );
  }
}
