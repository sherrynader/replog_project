import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_dates.dart';
import '../../core/progress_stats.dart';
import '../../models/weight_log.dart';
import '../../models/workout.dart';
import '../../notifiers/weight_notifier.dart';
import '../../widgets/minutes_card.dart';
import '../../widgets/page_header.dart';
import '../../widgets/progress_highlights.dart';
import '../../widgets/stat_list.dart';
import '../../widgets/week_bar_chart.dart';
import 'data_state.dart';
import 'home_colors.dart';
import 'sample_data.dart';
import 'weight_entry_sheet.dart';

/// Six weeks of workouts and minutes, the weights and the best lifts.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sampleWorkoutsProvider);

    return Scaffold(
      body: DataState(
        state: state,
        onRetry: () => ref.invalidate(sampleWorkoutsProvider),
        child: _buildContent(context, ref, state.items),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    List<Workout> workouts,
  ) {
    final weeks = weeklyStats(workouts, ref.watch(sampleActivitiesProvider));
    final weights = ref.watch(weightLogsProvider).items;
    final lifts = bestLifts(workouts);
    final white = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: HomeColors.surface,
    );

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // Ink block with the workouts chart
              PageHeader(
                color: HomeColors.ink,
                laneColor: HomeColors.inkLane,
                height: 320,
                heading: 'Progress',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Workouts per week', style: white),
                    const SizedBox(height: 8),
                    // Fixed room, so the bars grow up from the bottom
                    SizedBox(height: 152, child: WeekBarChart(weeks: weeks)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: _buildCards(context, weeks, weights, lifts),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: HomeColors.ink,
              foregroundColor: HomeColors.surface,
            ),
            onPressed: () => showWeightEntrySheet(context),
            child: const Text('Add weight'),
          ),
        ),
      ],
    );
  }

  Widget _buildCards(
    BuildContext context,
    List<WeekStats> weeks,
    List<WeightLog> weights,
    List<BestLift> lifts,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressHighlights(weights: weights, lifts: lifts),
        const SizedBox(height: 12),
        MinutesCard(weeks: weeks),
        const SizedBox(height: 12),
        StatList(
          title: 'Weights',
          emptyText: 'Add your first weight.',
          rows: [
            for (final log in weights)
              (
                label: formatDate(log.logDate),
                value: '${formatKg(log.weightKg)} kg',
              ),
          ],
          onRowTap: (index) => showWeightEntrySheet(context, weights[index]),
        ),
        const SizedBox(height: 12),
        StatList(
          title: 'Best lifts',
          emptyText: 'Record a workout with weights to see these.',
          rows: [
            for (final lift in lifts)
              (
                label: lift.exerciseName,
                value: '${formatKg(lift.weightKg)} kg',
              ),
          ],
        ),
      ],
    );
  }
}
