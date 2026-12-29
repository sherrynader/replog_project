import 'package:flutter/material.dart';

import '../core/goal_progress.dart';
import '../models/goal.dart';
import 'app_card.dart';
import 'goal_bar.dart';

/// The two weekly goals on the Activity tab. Tapping it opens every goal.
class WeeklyGoalsCard extends StatelessWidget {
  const WeeklyGoalsCard({super.key, required this.goals, required this.onTap});

  /// Every goal of the user. Only the weekly ones are shown.
  final List<GoalProgress> goals;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final weekly = [
      for (final progress in goals)
        if (progress.goal.type == GoalType.weeklyWorkouts ||
            progress.goal.type == GoalType.weeklyActiveMinutes)
          progress,
    ];

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Weekly goals', style: textTheme.titleLarge),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ],
          ),
          if (weekly.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Set a weekly goal to see your progress here.',
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          for (final progress in weekly)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: GoalBar(progress: progress),
            ),
        ],
      ),
    );
  }
}
