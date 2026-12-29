import 'package:flutter/material.dart';

/// A number between a minus and a plus button.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.label,
    required this.text,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;

  /// The number as the user sees it, such as 32.5.
  final String text;

  /// Null turns the button off, at the lowest number.
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onMinus,
            tooltip: 'Less $label',
            icon: const Icon(Icons.remove_rounded),
          ),
          Expanded(
            // Made smaller if the number is too wide for a small phone
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(text, style: textTheme.titleLarge),
                  Text(
                    label,
                    style: textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: onPlus,
            tooltip: 'More $label',
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
