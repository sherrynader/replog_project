import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// A rounded box for content. Give it [onTap] to make the whole card a button.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.color = AppColors.surface,
    this.onTap,
  });

  final Widget child;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Material gives the colour, and lets the tap ripple show on top of it.
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(24),
      // Keeps the ripple inside the round corners.
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }
}
