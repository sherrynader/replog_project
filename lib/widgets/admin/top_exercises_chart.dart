import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/admin_stats.dart';

/// The exercises that were logged most, each with a bar and its number.
class TopExercisesChart extends StatelessWidget {
  const TopExercisesChart({super.key, required this.exercises});

  /// The most logged one first.
  final List<NameCount> exercises;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final most = exercises.first.count;

    return Column(
      spacing: 12,
      children: [
        for (final exercise in exercises)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Text(exercise.name, style: textTheme.bodyLarge),
                  ),
                  Text('${exercise.count}', style: textTheme.labelLarge),
                ],
              ),
              // As wide as its part of the biggest number
              FractionallySizedBox(
                widthFactor: exercise.count / most,
                child: Container(
                  height: 12,
                  decoration: const BoxDecoration(
                    color: AppColors.blue,
                    borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
