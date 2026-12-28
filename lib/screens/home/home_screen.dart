import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/progress_stats.dart';
import '../../core/suggestion_rules.dart';
import '../../models/workout.dart';
import '../../widgets/home_top.dart';
import '../../widgets/last_workout_card.dart';
import '../../widgets/suggestion_card.dart';
import '../../widgets/today_numbers.dart';
import '../../widgets/week_strip.dart';
import 'data_state.dart';
import 'home_colors.dart';
import 'sample_data.dart';

/// The Home tab: today's numbers, this week's goal and a suggestion.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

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
    final thisWeek = weeklyStats(
      workouts,
      ref.watch(sampleActivitiesProvider),
      weeks: 1,
    ).single;
    // Makes the block taller when the user chose a larger font size
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final headerHeight = 304 * textScale;

    return SingleChildScrollView(
      child: Stack(
        children: [
          HomeTop(
            name: ref.watch(sampleProfileProvider).name,
            count: thisWeek.workoutCount,
            goal: ref.watch(sampleGoalProvider),
            height: headerHeight,
          ),
          // Starts higher, so the week strip covers the edge
          Padding(
            padding: EdgeInsets.fromLTRB(20, headerHeight - 32, 20, 20),
            child: _buildCards(context, ref, workouts, thisWeek.minutes),
          ),
        ],
      ),
    );
  }

  Widget _buildCards(
    BuildContext context,
    WidgetRef ref,
    List<Workout> workouts,
    int weekMinutes,
  ) {
    final muscle = leastTrainedMuscle(workouts);
    final sets = recentSets(workouts)[muscle]!;
    final water = waterToday(ref.watch(sampleWaterProvider));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WeekStrip(
          workoutDates: [for (final item in workouts) item.workoutDate],
        ),
        const SizedBox(height: 12),
        SuggestionCard(
          title: dayTitle(muscle),
          reason: suggestionReason(
            muscle,
            sets,
            isNewUser: workouts.isEmpty,
            daysSince: daysSinceTrained(workouts, muscle),
          ),
          onTap: () => context.push('/suggestion'),
        ),
        const SizedBox(height: 12),
        TodayNumbers(
          waterMl: water,
          waterShare: water / ref.watch(sampleWaterTargetProvider),
          minutes: activeMinutesToday(
            workouts,
            ref.watch(sampleActivitiesProvider),
          ),
          minutesShare: weekMinutes / ref.watch(sampleMinutesTargetProvider),
        ),
        const SizedBox(height: 12),
        LastWorkoutCard(workout: workouts.firstOrNull),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: HomeColors.ink,
            foregroundColor: HomeColors.surface,
          ),
          onPressed: () => context.push('/progress'),
          child: const Text('See progress'),
        ),
      ],
    );
  }
}
