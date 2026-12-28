import 'package:flutter/material.dart';

/// The card on Home that opens the suggested workout.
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

    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(title, style: textTheme.titleLarge),
        subtitle: Text('Suggested for you. $reason'),
        trailing: const Icon(Icons.arrow_forward_rounded),
      ),
    );
  }
}
