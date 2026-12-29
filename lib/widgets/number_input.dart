import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/workout_exercise.dart';
import 'number_wheel_picker.dart';

/// A tinted box with a number and a small label under it.
/// Tapping it opens the number wheel.
class NumberInput extends StatelessWidget {
  const NumberInput({
    super.key,
    required this.title,
    required this.label,
    required this.range,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String label;
  final NumberRange range;
  final double value;
  final ValueChanged<double> onChanged;

  Future<void> _openWheel(BuildContext context) async {
    final number = await showNumberWheel(
      context,
      title: title,
      unit: label,
      range: range,
      value: value,
    );
    // null means the user cancelled
    if (number != null && context.mounted) onChanged(number);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true, // screen readers say that it can be tapped
        child: InkWell(
          onTap: () => _openWheel(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              children: [
                // Made smaller if the number is too wide for the box
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      Text(formatNumber(value), style: textTheme.titleLarge),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.unfold_more_rounded,
                        size: 18,
                        color: AppColors.orange,
                      ),
                    ],
                  ),
                ),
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
      ),
    );
  }
}
