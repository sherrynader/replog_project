import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_dates.dart';
import '../../core/progress_stats.dart';
import '../../core/suggestion_rules.dart';
import '../../models/workout.dart';
import '../../widgets/last_workout_card.dart';
import '../../widgets/number_card.dart';
import '../../widgets/suggestion_card.dart';
import '../../widgets/today_numbers.dart';
import 'data_state.dart';
import 'sample_data.dart';

/// The Home tab: today's numbers, this week's goal and a suggestion.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sampleWorkoutsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi ${ref.watch(sampleProfileProvider).name}'),
      ),
      body: DataState(
        state: state,
        onRetry: () => ref.invalidate(sampleWorkoutsProvider),
        child: _buildCards(context, ref, state.items),
      ),
    );
  }

  Widget _buildCards(
    BuildContext context,
    WidgetRef ref,
    List<Workout> workouts,
  ) {
    final activities = ref.watch(sampleActivitiesProvider);
    final goal = ref.watch(sampleGoalProvider);
    final thisWeek = weeklyStats(workouts, activities, weeks: 1).single;
    final muscle = leastTrainedMuscle(workouts);
    final sets = recentSets(workouts)[muscle]!;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(formatDate(DateTime.now())),
        const SizedBox(height: 12),
        // This week against the weekly goal
        NumberCard(
          label: 'Workouts this week',
          number: '${thisWeek.workoutCount}',
          unit: goal == null ? 'no goal set' : 'of $goal',
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        const SizedBox(height: 12),
        SuggestionCard(
          title: dayTitle(muscle),
          reason: sets == 0
              ? 'No $muscle in 7 days.'
              : 'Only $sets $muscle sets in 7 days.',
          onTap: () => context.push('/suggestion'),
        ),
        const SizedBox(height: 12),
        TodayNumbers(
          waterMl: waterToday(ref.watch(sampleWaterProvider)),
          minutes: activeMinutesToday(workouts, activities),
        ),
        const SizedBox(height: 12),
        LastWorkoutCard(workout: workouts.firstOrNull),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => context.push('/progress'),
          child: const Text('See progress'),
        ),
      ],
    );
  }
}
