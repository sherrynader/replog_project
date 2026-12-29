import 'package:flutter/material.dart';

/// A rounded box for content. Give it [onTap] to make the whole card a button.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.color, this.onTap});

  final Widget child;

  /// Leave out for the normal card colour of the theme.
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Material gives the colour, and lets the tap ripple show on top of it.
    return Material(
      color: color ?? Theme.of(context).colorScheme.surface,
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
