import 'package:flutter/material.dart';

import '../app_card.dart';

/// The white card around a chart, with its title.
/// It shows [emptyText] in place of the chart while [isEmpty].
class AdminChartCard extends StatelessWidget {
  const AdminChartCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isEmpty,
    required this.emptyText,
    required this.child,
  });

  final String title;
  final String subtitle;
  final bool isEmpty;
  final String emptyText;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(subtitle, style: muted),
          const SizedBox(height: 16),
          if (isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                emptyText,
                style: textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            child,
        ],
      ),
    );
  }
}
