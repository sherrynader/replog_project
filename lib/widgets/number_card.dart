import 'package:flutter/material.dart';

/// A coloured card with a small label and one large number.
/// The [child], such as a progress bar or a short text, goes at the bottom.
class NumberCard extends StatelessWidget {
  const NumberCard({
    super.key,
    required this.number,
    required this.label,
    required this.color,
    this.unit,
    this.icon,
    this.child,
  });

  final String number;
  final String label;
  final Color color;
  final String? unit;
  final IconData? icon;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final iconColor = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon and label
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 22, color: iconColor),
                const SizedBox(width: 8),
              ],
              Expanded(child: Text(label, style: textTheme.bodyMedium)),
            ],
          ),
          const SizedBox(height: 12),
          // Number and unit, made smaller if they are too wide for the card
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(number, style: textTheme.displaySmall),
                if (unit != null) ...[
                  const SizedBox(width: 8),
                  Text(unit!, style: textTheme.bodyMedium),
                ],
              ],
            ),
          ),
          if (child != null) ...[const SizedBox(height: 12), child!],
        ],
      ),
    );
  }
}
