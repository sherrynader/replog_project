import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/suggestion_rules.dart';

/// One muscle group as a button: its name, sets and a bar towards the target.
class MuscleTile extends StatelessWidget {
  const MuscleTile({
    super.key,
    required this.muscle,
    required this.sets,
    required this.isSelected,
    required this.isSuggested,
    required this.onTap,
  });

  final String muscle;
  final int sets;

  /// Whether its workout is on screen. It is orange then.
  final bool isSelected;
  final bool isSuggested;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final name = muscle[0].toUpperCase() + muscle.substring(1);
    // The orange tint stays light in dark mode, so its text stays ink
    final textColor = isSelected ? AppColors.ink : null;
    final style = textTheme.bodyMedium?.copyWith(
      fontWeight: isSelected ? FontWeight.bold : null,
      color: textColor,
    );
    final isReached = sets >= weeklySetTarget;

    return Semantics(
      button: true,
      selected: isSelected,
      onTap: onTap,
      // Read as one sentence, not as separate things
      label:
          '$name, $sets of $weeklySetTarget sets'
          '${isReached ? ', target reached' : ''}'
          '${isSuggested ? ', suggested' : ''}',
      excludeSemantics: true,
      child: Material(
        color: isSelected
            ? AppColors.orangeTint
            : Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Name on the left, sets on the right. With very large text
                // the sets move to a second line.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 4,
                  children: [
                    // Shrinks a long name instead of breaking it
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(name, style: style),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isReached)
                            Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: isSelected
                                  ? AppColors.teal
                                  : Theme.of(context).colorScheme.tertiary,
                            ),
                          Text(
                            isReached ? '$sets' : '$sets/$weeklySetTarget',
                            style: style,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  // Never more than full
                  value: (sets / weeklySetTarget).clamp(0.0, 1.0),
                  color: isSelected
                      ? AppColors.orange
                      : Theme.of(context).colorScheme.primary,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                if (isSuggested) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Suggested',
                    style: textTheme.bodyMedium?.copyWith(color: textColor),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
