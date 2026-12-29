import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/app_dates.dart';
import '../../core/list_state.dart';
import '../../core/progress_stats.dart';
import '../../models/activity.dart';
import '../../models/goal.dart';
import '../../models/water_log.dart';
import '../../notifiers/activities_notifier.dart';
import '../../notifiers/goals_notifier.dart';
import '../../notifiers/water_notifier.dart';
import '../../widgets/activity_card.dart';
import '../../widgets/app_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/water_header.dart';
import '../../widgets/weekly_goals_card.dart';

/// The Activity tab: today's water, the weekly goals and the activities.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activitiesState = ref.watch(activitiesProvider);

    // Light status bar icons, because the header is dark
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        // Everything scrolls together. Each part is a "sliver".
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildWater(ref)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: WeeklyGoalsCard(
                  goals: ref.watch(goalProgressProvider),
                  onTap: () => context.push('/goals'),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _buildCoachCard(context)),
            ..._buildActivities(context, ref, activitiesState),
            // Keeps the add button off the last card
            const SliverToBoxAdapter(child: SizedBox(height: 96)),
          ],
        ),
        // Flutter leaves 16 on the right, and the design uses 20
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(right: 4),
          child: _buildAddButton(context),
        ),
      ),
    );
  }

  Widget _buildWater(WidgetRef ref) {
    final waterState = ref.watch(waterLogsProvider);
    final notifier = ref.read(waterLogsProvider.notifier);
    final lastDrink = lastDrinkToday(waterState.items);

    int? target;
    for (final goal in ref.watch(goalsProvider).items) {
      if (goal.type == GoalType.dailyWater) target = goal.target.round();
    }

    return WaterHeader(
      amountMl: waterToday([
        for (final log in waterState.items)
          (date: log.logDate, ml: log.amountMl),
      ]),
      targetMl: target,
      isBusy: waterState.isLoading,
      error: waterState.error,
      onAdd: (ml) {
        notifier.addItem(WaterLog(amountMl: ml, logDate: DateTime.now()));
      },
      onUndo: lastDrink == null
          ? null
          : () => notifier.deleteItem(lastDrink.id!),
      onRetry: notifier.load,
    );
  }

  /// Opens the AI Coach.
  Widget _buildCoachCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: AppCard(
        color: AppColors.tealTint,
        onTap: () => context.push('/coach'),
        child: Row(
          children: [
            const Icon(Icons.forum_rounded, color: AppColors.ink),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Ask the AI Coach',
                // The card stays light in dark mode, so its text stays dark
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: AppColors.ink),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.ink),
          ],
        ),
      ),
    );
  }

  /// Chooses between the four states: data, loading, error and empty.
  List<Widget> _buildActivities(
    BuildContext context,
    WidgetRef ref,
    ListState<Activity> activitiesState,
  ) {
    final activities = activitiesState.items;
    final error = activitiesState.error;

    if (activities.isNotEmpty) {
      final today = [
        for (final activity in activities)
          if (isToday(activity.activityDate)) activity,
      ];
      final earlier = [
        for (final activity in activities)
          if (!isToday(activity.activityDate)) activity,
      ];
      return [
        ..._buildSection(context, 'Today', today),
        ..._buildSection(context, 'Earlier', earlier),
      ];
    }
    if (activitiesState.isLoading) {
      return [_buildMessage(const LoadingView())];
    }
    if (error != null) {
      return [
        _buildMessage(
          ErrorView(
            message: error,
            onRetry: () => ref.read(activitiesProvider.notifier).load(),
          ),
        ),
      ];
    }
    return [
      _buildMessage(
        const EmptyView(
          icon: Icons.directions_run_rounded,
          title: 'No activities yet',
          message: 'Add a walk, a run or anything that got you moving.',
        ),
      ),
    ];
  }

  Widget _buildMessage(Widget message) {
    // The space on the sides keeps the text off the add button
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(64, 24, 64, 0),
        child: message,
      ),
    );
  }

  /// A small title with its cards under it, or nothing without cards.
  List<Widget> _buildSection(
    BuildContext context,
    String title,
    List<Activity> activities,
  ) {
    if (activities.isEmpty) return [];

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        sliver: SliverToBoxAdapter(
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverList.builder(
          itemCount: activities.length,
          itemBuilder: (context, index) {
            final activity = activities[index];
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ActivityCard(
                activity: activity,
                onTap: () => context.push('/activity/form', extra: activity),
              ),
            );
          },
        ),
      ),
    ];
  }

  Widget _buildAddButton(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: FloatingActionButton(
        heroTag: null, // other tabs have an add button too
        tooltip: 'New activity',
        elevation: 0,
        highlightElevation: 0,
        backgroundColor: AppColors.orange,
        foregroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        onPressed: () => context.push('/activity/form'),
        child: const Icon(Icons.add_rounded, size: 32),
      ),
    );
  }
}
