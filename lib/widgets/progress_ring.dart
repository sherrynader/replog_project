import 'package:flutter/material.dart';

/// A ring that shows how much of a target is done.
/// The [child], such as an icon or a number, sits in the middle.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.target,
    required this.color,
    required this.trackColor,
    this.size = 104,
    this.strokeWidth = 14,
    this.child,
  });

  final double value;
  final double target;
  final Color color;
  final Color trackColor;
  final double size;
  final double strokeWidth;
  final Widget? child;

  /// Done divided by target, always between 0 (empty) and 1 (full).
  double get progress {
    if (target <= 0) return 0; // avoids dividing by zero
    return (value / target).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The ring fills the whole box
          Positioned.fill(
            child: CircularProgressIndicator(
              value: progress,
              color: color,
              backgroundColor: trackColor,
              strokeWidth: strokeWidth,
              strokeCap: StrokeCap.round,
              strokeAlign: CircularProgressIndicator.strokeAlignInside,
            ),
          ),
          // The content goes last, so it sits on top
          ?child,
        ],
      ),
    );
  }
}
