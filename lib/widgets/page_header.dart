import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/home/home_colors.dart';
import '../screens/home/home_header.dart';

/// The top block of a page you can go back from.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.color,
    required this.laneColor,
    this.height,
    required this.heading,
    required this.child,
  });

  final Color color;
  final Color laneColor;
  /// Leave out to make the block as tall as its content.
  final double? height;
  final String heading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

    return HomeHeader(
      color: color,
      laneColor: laneColor,
      height: height == null ? null : height! * textScale,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button and heading
          Row(
            children: [
              IconButton(
                onPressed: () => context.canPop() ? context.pop() : null,
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back_rounded),
                color: HomeColors.surface,
                style: IconButton.styleFrom(backgroundColor: laneColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  heading,
                  style: textTheme.titleLarge?.copyWith(
                    color: HomeColors.surface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
