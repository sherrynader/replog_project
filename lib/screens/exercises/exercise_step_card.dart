import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/app_card.dart';

/// Splits instructions into steps: one for each sentence or new line.
List<String> splitIntoSteps(String instructions) {
  final List<String> steps = [];

  // A sentence ends with . ! or ? followed by a space.
  for (final part in instructions.split(RegExp(r'(?<=[.!?])\s+|\n'))) {
    if (part.trim().isNotEmpty) steps.add(part.trim());
  }
  return steps;
}

/// One numbered step. It fades in and slides up when the screen opens.
class ExerciseStepCard extends StatelessWidget {
  const ExerciseStepCard({
    super.key,
    required this.number,
    required this.text,
    required this.color,
  });

  final int number;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // The value goes from 0 to 1. Later steps take longer, so the cards
    // arrive one after another.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + number * 150),
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - value)), // starts 24 lower
          child: child,
        ),
      ),
      child: AppCard(
        child: Row(
          spacing: 16,
          children: [
            // The number in a coloured circle.
            CircleAvatar(
              radius: 22,
              backgroundColor: color,
              child: Text(
                '$number',
                style: textTheme.titleLarge?.copyWith(color: AppColors.ink),
              ),
            ),
            Expanded(child: Text(text, style: textTheme.bodyLarge)),
          ],
        ),
      ),
    );
  }
}
