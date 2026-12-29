import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_dates.dart';
import '../core/progress_stats.dart';
import '../models/activity.dart';
import 'app_card.dart';

/// One activity in the list: an icon, its name, the minutes and the distance.
class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.activity, required this.onTap});

  final Activity activity;
  final VoidCallback onTap;

  IconData get _icon {
    switch (activity.type) {
      case ActivityType.walk:
        return Icons.directions_walk_rounded;
      case ActivityType.run:
        return Icons.directions_run_rounded;
      case ActivityType.cycle:
        return Icons.directions_bike_rounded;
      case ActivityType.swim:
        return Icons.pool_rounded;
      case ActivityType.other:
        return Icons.sports_rounded;
    }
  }

  String get _details {
    final distance = activity.distanceKm;
    final parts = [
      if (!isToday(activity.activityDate)) formatDate(activity.activityDate),
      '${activity.durationMin} min',
      // formatKg only drops a useless .0, so it works for km too
      if (distance != null) '${formatKg(distance)} km',
    ];
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.tealTint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(_icon, color: AppColors.ink),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity.type.label, style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  _details,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
