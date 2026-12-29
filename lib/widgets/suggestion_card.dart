import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import 'app_card.dart';

/// A card on Home that opens a suggested workout. The first one is dark, and
/// the second choice is a quieter card.
class SuggestionCard extends StatelessWidget {
  const SuggestionCard({
    super.key,
    required this.title,
    required this.reason,
    required this.onTap,
    this.isSecondary = false,
  });

  final String title;
  final String reason;
  final VoidCallback onTap;
  final bool isSecondary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final titleStyle = isSecondary
        ? textTheme.titleLarge
        : textTheme.displaySmall?.copyWith(color: AppColors.surface);
    final reasonColor = isSecondary
        ? colors.onSurfaceVariant
        : AppColors.blueTint;

    return AppCard(
      color: isSecondary ? null : AppColors.ink,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: titleStyle),
                Text(
                  reason,
                  style: textTheme.bodyMedium?.copyWith(color: reasonColor),
                ),
              ],
            ),
          ),
          if (isSecondary)
            const Icon(Icons.chevron_right_rounded)
          else
            const CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.orange,
              foregroundColor: AppColors.ink,
              child: Icon(Icons.arrow_forward_rounded),
            ),
        ],
      ),
    );
  }
}
