import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_dates.dart';
import '../../core/progress_stats.dart';
import '../../core/suggestion_rules.dart';
import '../../models/weight_log.dart';
import '../../models/workout.dart';
import '../../notifiers/weight_notifier.dart';
import '../../widgets/minutes_card.dart';
import '../../widgets/muscle_balance_card.dart';
import '../../widgets/page_header.dart';
import '../../widgets/progress_highlights.dart';
import '../../widgets/stat_list.dart';
import '../../widgets/target_weight_card.dart';
import '../../widgets/week_chart_section.dart';
import '../../widgets/weight_trend_card.dart';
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
    final goal = ref.watch(sampleGoalProvider);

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
                heading: 'Progress',
                child: WeekChartSection(weeks: weeks, goal: goal),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: _buildCards(
                  context,
                  weeks,
                  weights,
                  lifts,
                  recentSets(workouts, days: 30),
                  ref.watch(sampleTargetWeightProvider),
                ),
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
    Map<String, int> muscleSets,
    double? target,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressHighlights(weights: weights, lifts: lifts),
        const SizedBox(height: 12),
        WeightTrendCard(weights: weights),
        const SizedBox(height: 12),
        TargetWeightCard(
          weights: weights,
          target: target,
          onSetTarget: () => context.push('/goals/form'),
        ),
        const SizedBox(height: 12),
        MuscleBalanceCard(sets: muscleSets),
        const SizedBox(height: 12),
        MinutesCard(weeks: weeks),
        const SizedBox(height: 12),
        StatList(
          title: 'Weights',
          emptyText: 'Add your first weight.',
          rows: [
            for (final log in weights)
              StatRow(formatDate(log.logDate), '${formatKg(log.weightKg)} kg'),
          ],
          onRowTap: (index) => showWeightEntrySheet(context, weights[index]),
        ),
        const SizedBox(height: 12),
        StatList(
          title: 'Personal records',
          emptyText: 'Record a workout with weights to see these.',
          rows: [
            for (final lift in lifts)
              StatRow(
                lift.exerciseName,
                '${formatKg(lift.weightKg)} kg',
                detail: formatDate(lift.date),
                isNew: lift.isNew,
              ),
          ],
        ),
      ],
    );
  }
}
