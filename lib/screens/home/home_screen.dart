import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/progress_stats.dart';
import '../../core/suggestion_rules.dart';
import '../../models/goal.dart';
import '../../models/workout.dart';
import '../../notifiers/activities_notifier.dart';
import '../../notifiers/exercises_notifier.dart';
import '../../notifiers/goals_notifier.dart';
import '../../notifiers/profile_notifier.dart';
import '../../notifiers/tab_index_notifier.dart';
import '../../notifiers/water_notifier.dart';
import '../../notifiers/weight_notifier.dart';
import '../../notifiers/workouts_notifier.dart';
import '../../widgets/app_card.dart';
import '../../widgets/home_top.dart';
import '../../widgets/recent_workouts.dart';
import '../../widgets/section_title.dart';
import '../../widgets/suggestion_card.dart';
import '../../widgets/today_numbers.dart';
import '../../widgets/weather_tip_card.dart';
import '../../widgets/week_chart_section.dart';
import '../../widgets/week_strip.dart';
import 'dashboard_data.dart';
import 'data_state.dart';
import 'pull_to_refresh.dart';

/// The Home tab: this week's goal, a suggestion, today's numbers, the last
/// workouts and a chart of the last weeks.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workouts = ref.watch(workoutsProvider);
    final state = combinedState([
      workouts,
      ref.watch(activitiesProvider),
      ref.watch(waterLogsProvider),
      ref.watch(goalsProvider),
    ]);

    return Scaffold(
      body: DataState(
        state: state,
        onRetry: () => _reload(ref),
        // Progress is only linked from Home, so it must be offered here too
        errorAction:
            state.error != null &&
                ref.watch(weightLogsProvider).items.isNotEmpty
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: TextButton(
                  onPressed: () => context.push('/progress'),
                  child: const Text('Show saved weights'),
                ),
              )
            : null,
        child: _buildContent(context, ref, ref.watch(doneWorkoutsProvider)),
      ),
    );
  }

  Future<void> _reload(WidgetRef ref) {
    return Future.wait([
      ref.read(workoutsProvider.notifier).load(),
      ref.read(activitiesProvider.notifier).load(),
      ref.read(waterLogsProvider.notifier).load(),
      ref.read(goalsProvider.notifier).load(),
      // The suggestion is picked from these
      ref.read(exercisesProvider.notifier).load(),
    ]);
  }

  bool _hasFailed(WidgetRef ref) {
    return [
      ref.read(workoutsProvider),
      ref.read(activitiesProvider),
      ref.read(waterLogsProvider),
      ref.read(goalsProvider),
      ref.read(exercisesProvider),
    ].any((list) => list.error != null);
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    List<Workout> workouts,
  ) {
    final thisWeek = weeklyStats(
      workouts,
      ref.watch(activityMinutesProvider),
      weeks: 1,
    ).single;
    // Makes the block taller when the user chose a larger font size
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final goal = ref
        .watch(goalTargetProvider(GoalType.weeklyWorkouts))
        ?.round();
    // The first name only. Empty while the profile is still loading
    final name = ref.watch(profileProvider)?.fullName.split(' ').first ?? '';
    // The "Set a goal" link needs one more line
    final headerHeight = (goal == null ? 344 : 304) * textScale;

    return PullToRefresh(
      reload: () => _reload(ref),
      hasFailed: () => _hasFailed(ref),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Stack(
          children: [
            HomeTop(
              name: name,
              photoUrl: ref.watch(profileProvider)?.avatarUrl,
              count: thisWeek.workoutCount,
              goal: goal,
              streak: weekStreak(workouts),
              isBack: isReturning(workouts, ref.watch(activityMinutesProvider)),
              height: headerHeight,
              onSetGoal: () => context.push('/goals/form'),
            ),
            // Starts higher, so the week strip covers the edge
            Padding(
              padding: EdgeInsets.fromLTRB(20, headerHeight - 32, 20, 20),
              child: _buildCards(context, ref, workouts, thisWeek.minutes),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCards(
    BuildContext context,
    WidgetRef ref,
    List<Workout> workouts,
    int weekMinutes,
  ) {
    final cardio = recentCardio(ref.watch(activitiesProvider).items);
    final library = ref.watch(exerciseChoicesProvider);
    final first = leastTrainedMuscle(
      workouts,
      cardio: cardio,
      library: library,
    );
    final second = leastTrainedMuscle(
      workouts,
      cardio: cardio,
      library: library,
      except: first,
    );
    final sets = recentSets(workouts);
    final water = waterToday(ref.watch(waterAmountsProvider));
    final waterTarget = ref.watch(goalTargetProvider(GoalType.dailyWater));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WeekStrip(
          workoutDates: [for (final item in workouts) item.workoutDate],
        ),
        const SizedBox(height: 12),
        const SectionTitle(title: 'Suggested for you'),
        SuggestionCard(
          title: dayTitle(first),
          reason: suggestionReason(
            first,
            sets[first]!,
            isNewUser: workouts.isEmpty,
            daysSince: daysSinceTrained(workouts, first),
            resting: skippedResting(workouts, first),
            legsRestAfter: legsRestAfter(workouts, cardio),
          ),
          onTap: () => context.push('/suggestion'),
        ),
        const SizedBox(height: 12),
        SuggestionCard(
          title: dayTitle(second),
          reason: 'Another good choice today',
          isSecondary: true,
          onTap: () => context.push('/suggestion', extra: second),
        ),
        const SizedBox(height: 12),
        const SectionTitle(title: 'Today'),
        TodayNumbers(
          waterMl: water,
          waterTarget: waterTarget?.round(),
          minutes: activeMinutesToday(
            workouts,
            ref.watch(activityMinutesProvider),
          ),
          weekMinutes: weekMinutes,
          weekTarget: ref
              .watch(goalTargetProvider(GoalType.weeklyActiveMinutes))
              ?.round(),
          // Water is added with the buttons on the Activity tab
          onAddWater: () => ref.read(tabIndexProvider.notifier).select(3),
          onLogActivity: () => context.push('/activity/form'),
        ),
        const WeatherTipCard(),
        const SizedBox(height: 12),
        RecentWorkouts(
          // The ones to start come first
          workouts: [...ref.watch(plannedWorkoutsProvider), ...workouts],
          onOpen: (workout) =>
              context.push('/workouts/details', extra: workout),
          onSeeAll: () => ref.read(tabIndexProvider.notifier).select(1),
          onRecord: () => context.push('/workouts/form'),
        ),
        const SizedBox(height: 12),
        SectionTitle(
          title: 'My progress',
          linkLabel: 'See progress',
          onTap: () => context.push('/progress'),
        ),
        // The same chart as on the Progress page
        AppCard(
          color: AppColors.ink,
          child: WeekChartSection(
            weeks: weeklyStats(workouts, ref.watch(activityMinutesProvider)),
            goal: ref
                .watch(goalTargetProvider(GoalType.weeklyWorkouts))
                ?.round(),
          ),
        ),
      ],
    );
  }
}
