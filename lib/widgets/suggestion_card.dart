import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import 'app_card.dart';

/// The ink card on Home that opens the suggested workout.
class SuggestionCard extends StatelessWidget {
  const SuggestionCard({
    super.key,
    required this.title,
    required this.reason,
    required this.onTap,
  });

  final String title;
  final String reason;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final small = textTheme.bodyMedium?.copyWith(color: AppColors.blueTint);

    return AppCard(
      color: AppColors.ink,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Suggested for you', style: small),
                Text(
                  title,
                  style: textTheme.displaySmall?.copyWith(
                    color: AppColors.surface,
                  ),
                ),
                Text(reason, style: small),
              ],
            ),
          ),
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
