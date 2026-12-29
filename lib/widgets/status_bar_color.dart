import 'package:flutter/material.dart';

/// Colours the space behind the clock and battery while the page is scrolled,
/// so the cards do not mix with them. Use the colour of the page's header.
class StatusBarColor extends StatefulWidget {
  const StatusBarColor({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  State<StatusBarColor> createState() => _StatusBarColorState();
}

class _StatusBarColorState extends State<StatusBarColor> {
  bool _isScrolled = false;

  /// Runs on every scroll. It rebuilds only when the answer changes.
  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis == Axis.vertical) {
      final isScrolled = notification.metrics.pixels > 0;
      if (isScrolled != _isScrolled) setState(() => _isScrolled = isScrolled);
    }
    return false; // other widgets may hear the scroll too
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.child,
        ),
        if (_isScrolled)
          Container(
            height: MediaQuery.paddingOf(context).top,
            color: widget.color,
          ),
      ],
    );
  }
}
