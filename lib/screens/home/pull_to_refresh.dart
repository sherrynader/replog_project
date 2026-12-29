import 'package:flutter/material.dart';

import '../../widgets/app_message.dart';

/// Pulling down loads the screen's data again. The content stays on screen, so
/// a message says when that did not work.
class PullToRefresh extends StatelessWidget {
  const PullToRefresh({
    super.key,
    required this.reload,
    required this.hasFailed,
    required this.child,
  });

  final Future<void> Function() reload;

  /// Asked after [reload], whether any list could not load.
  final bool Function() hasFailed;

  /// Something that scrolls, even when it is shorter than the screen.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      // Starts below the status bar
      edgeOffset: MediaQuery.paddingOf(context).top,
      onRefresh: () async {
        await reload();
        if (!context.mounted || !hasFailed()) return;
        showAppMessage(
          context,
          'Could not refresh. Check your internet.',
          isError: true,
        );
      },
      child: child,
    );
  }
}
