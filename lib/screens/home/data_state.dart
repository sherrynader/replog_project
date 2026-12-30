import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/list_state.dart';
import '../../widgets/state_views.dart';

/// Picks what a screen shows: the shared loading view, the shared error view
/// with Retry, or [child] once there is data to show. After that, [child]
/// stays while the lists load again, so a refresh never clears the screen. A
/// first load that takes more than 10 seconds counts as failed, so one stalled
/// request cannot hide everything for ever.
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

  /// Shown in place of the error view, or null. It is given what to call to
  /// try again.
  final Widget Function(VoidCallback retry)? fallback;

  /// How long the first load may take.
  static const timeLimit = Duration(seconds: 10);

  @override
  State<DataState> createState() => _DataStateState();
}

class _DataStateState extends State<DataState> {
  bool _hasShown = false; // only remembered while the screen is open
  bool _isTooSlow = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// Counts the time of a first load, and forgets it when the load ends.
  void _watchTime() {
    if (!widget.state.isLoading) {
      _stopTimer();
      _isTooSlow = false;
    } else if (!_isTooSlow) {
      _timer ??= Timer(DataState.timeLimit, () {
        if (mounted) setState(() => _isTooSlow = true);
      });
    }
  }

  void _retry() {
    _stopTimer();
    setState(() => _isTooSlow = false);
    widget.onRetry();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final error = state.error;
    // Empty counts as data: the child explains it
    final isReady = !state.isLoading && error == null;
    if (_hasShown || state.items.isNotEmpty || isReady) {
      _hasShown = true;
      _stopTimer();
      return widget.child;
    }

    _watchTime();
    final isLoading = state.isLoading && !_isTooSlow;
    final fallback = widget.fallback;
    if (!isLoading && fallback != null) return fallback(_retry);

    return SafeArea(
      child: Stack(
        children: [
          isLoading
              ? const LoadingView()
              : ErrorView(
                  message:
                      error ?? 'This is taking too long. Check your internet.',
                  onRetry: _retry,
                ),
          if (!isLoading && widget.errorAction != null)
            Align(alignment: Alignment.bottomCenter, child: widget.errorAction),
          // Screens opened from Home still need a way back
          if (Navigator.canPop(context)) const BackButton(),
        ],
      ),
    );
  }
}
