import 'package:flutter/material.dart';

/// A rounded box for content. Give it [onTap] to make the whole card a button.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;

  /// Leave out for the normal card colour of the theme.
  final Color? color;

  /// Gives the card an edge, such as for a chosen card.
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Material gives the colour, and lets the tap ripple show on top of it.
    return Material(
      color: color ?? Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: borderColor == null
            ? BorderSide.none
            : BorderSide(color: borderColor!, width: 3),
      ),
      // Keeps the ripple inside the round corners.
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }
}
