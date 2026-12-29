import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/app_dates.dart';
import '../../core/progress_stats.dart';
import '../../core/suggestion_rules.dart';
import '../../models/goal.dart';
import '../../models/weight_log.dart';
import '../../models/workout.dart';
import '../../notifiers/activities_notifier.dart';
import '../../notifiers/goals_notifier.dart';
import '../../notifiers/weight_notifier.dart';
import '../../notifiers/workouts_notifier.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_message.dart';
import '../../widgets/minutes_card.dart';
import '../../widgets/muscle_balance_card.dart';
import '../../widgets/page_header.dart';
import '../../widgets/saved_weights_view.dart';
import '../../widgets/stat_list.dart';
import '../../widgets/status_bar_color.dart';
import '../../widgets/target_weight_card.dart';
import '../../widgets/week_chart_section.dart';
import '../../widgets/weight_trend_card.dart';
import 'dashboard_data.dart';
import 'data_state.dart';
import 'pull_to_refresh.dart';
import 'weight_history_sheet.dart';
import 'weight_entry_sheet.dart';

/// Six weeks of workouts and minutes, the weights and the best lifts.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workouts = ref.watch(workoutsProvider);
    final state = combinedState([
      workouts,
      ref.watch(activitiesProvider),
      ref.watch(weightLogsProvider),
      ref.watch(goalsProvider),
    ]);
    // With weights already on screen, a failed reload would go unnoticed
    ref.listen(weightLogsProvider, (previous, next) {
      // Only a reload: the sheet shows its own saving errors
      final didReloadFail =
          (previous?.isLoading ?? false) &&
          next.error != null &&
          next.items.isNotEmpty;
      if (!didReloadFail) return;
      showAppMessage(
        context,
        next.error!,
        isError: true,
        isAboveAddButton: true,
      );
    });

    final weights = ref.watch(weightLogsProvider).items;
    return Scaffold(
      body: StatusBarColor(
        color: AppColors.ink,
        child: DataState(
          state: state,
          onRetry: () => _reload(ref),
          // Without internet, the weights saved on the phone are worth showing
          fallback: weights.isEmpty
              ? null
              : SavedWeightsView(
                  weights: weights,
                  onRetry: () => _reload(ref),
                  onSeeAll: () =>
                      showWeightHistorySheet(context, canEdit: false),
                ),
          child: _buildContent(context, ref, ref.watch(doneWorkoutsProvider)),
        ),
      ),
    );
  }

  Future<void> _reload(WidgetRef ref) {
    return Future.wait([
      ref.read(workoutsProvider.notifier).load(),
      ref.read(activitiesProvider.notifier).load(),
      ref.read(weightLogsProvider.notifier).load(),
      ref.read(goalsProvider.notifier).load(),
    ]);
  }

  bool _hasFailed(WidgetRef ref) {
    return [
      ref.read(workoutsProvider),
      ref.read(activitiesProvider),
      ref.read(weightLogsProvider),
      ref.read(goalsProvider),
    ].any((list) => list.error != null);
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    List<Workout> workouts,
  ) {
    final weeks = weeklyStats(workouts, ref.watch(activityMinutesProvider));
    final weights = ref.watch(weightLogsProvider).items;
    final lifts = bestLifts(workouts);
    final goal = ref
        .watch(goalTargetProvider(GoalType.weeklyWorkouts))
        ?.round();

    return Column(
      children: [
        Expanded(
          child: PullToRefresh(
            reload: () => _reload(ref),
            hasFailed: () => _hasFailed(ref),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                // Ink block with the workouts chart
                PageHeader(
                  color: AppColors.ink,
                  laneColor: AppColors.inkLane,
                  heading: 'Progress',
                  child: WeekChartSection(weeks: weeks, goal: goal),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: _buildCards(
                    context,
                    weeks,
                    goal,
                    weights,
                    lifts,
                    recentSets(workouts),
                    ref.watch(goalTargetProvider(GoalType.targetWeight)),
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: AppButton(
            label: 'Add weight',
            isSecondary: true,
            onPressed: () => showWeightEntrySheet(context),
          ),
        ),
      ],
    );
  }

  Widget _buildCards(
    BuildContext context,
    List<WeekStats> weeks,
    int? goal,
    List<WeightLog> weights,
    List<BestLift> lifts,
    Map<String, int> muscleSets,
    double? target,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // What the numbers below add up to, before any of them
        AppCard(
          child: Text(
            weekSummary(weeks, goal),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 12),
        WeightTrendCard(weights: weights),
        // Without a weight, the card above says what to do
        if (weights.isNotEmpty) ...[
          const SizedBox(height: 12),
          TargetWeightCard(
            weights: weights,
            target: target,
            onSetTarget: () =>
                context.push('/goals/form', extra: GoalType.targetWeight),
          ),
          const SizedBox(height: 12),
          StatList(
            title: 'Weights',
            emptyText: 'Add your first weight.',
            rows: [
              for (final log in weights)
                StatRow(
                  formatDate(log.logDate),
                  '${formatKg(log.weightKg)} kg',
                ),
            ],
            onRowTap: (index) => showWeightEntrySheet(context, weights[index]),
            onSeeAll: () => showWeightHistorySheet(context),
          ),
        ],
        const SizedBox(height: 12),
        MuscleBalanceCard(sets: muscleSets),
        const SizedBox(height: 12),
        MinutesCard(weeks: weeks),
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
