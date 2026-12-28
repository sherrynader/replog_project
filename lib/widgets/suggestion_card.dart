import 'package:flutter/material.dart';

import '../screens/home/home_colors.dart';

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
    final small = textTheme.bodyMedium?.copyWith(color: HomeColors.blueTint);

    return Material(
      color: HomeColors.ink,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                        color: HomeColors.surface,
                      ),
                    ),
                    Text(reason, style: small),
                  ],
                ),
              ),
              const CircleAvatar(
                radius: 24,
                backgroundColor: HomeColors.orange,
                foregroundColor: HomeColors.ink,
                child: Icon(Icons.arrow_forward_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
