import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_dates.dart';
import '../core/progress_stats.dart';
import '../models/weight_log.dart';
import 'page_header.dart';
import 'stat_list.dart';
import 'weight_trend_card.dart';

/// Progress when it cannot load: the weights saved on the phone, to read only.
/// The rest of the screen needs data that is not kept on the phone.
class SavedWeightsView extends StatelessWidget {
  const SavedWeightsView({
    super.key,
    required this.weights,
    required this.onRetry,
    required this.onSeeAll,
  });

  /// Newest first.
  final List<WeightLog> weights;

  final VoidCallback onRetry;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        PageHeader(
          color: AppColors.ink,
          laneColor: AppColors.inkLane,
          heading: 'Progress',
          child: Text(
            'The rest could not load. These are the weights saved on this phone.',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.surface),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
              const SizedBox(height: 12),
              WeightTrendCard(weights: weights),
              const SizedBox(height: 12),
              StatList(
                title: 'Weights',
                onSeeAll: onSeeAll,
                rows: [
                  for (final log in weights)
                    StatRow(
                      formatDate(log.logDate),
                      '${formatKg(log.weightKg)} kg',
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
