import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/app_dates.dart';
import '../../core/list_state.dart';
import '../../models/workout.dart';
import '../../notifiers/workouts_notifier.dart';
import '../../widgets/state_views.dart';
import '../../widgets/week_section.dart';
import '../../widgets/workout_history_header.dart';

/// The Workouts tab: this week's numbers and every workout, grouped by week.
class WorkoutHistoryScreen extends ConsumerWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutsState = ref.watch(workoutsProvider);

    // Light status bar icons, because the header is dark
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            WorkoutHistoryHeader(workouts: ref.watch(doneWorkoutsProvider)),
            Expanded(child: _buildBody(context, ref, workoutsState)),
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

  /// Chooses between the four states: loading, error, empty and data.
  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    ListState<Workout> workoutsState,
  ) {
    final error = workoutsState.error;

    if (workoutsState.items.isNotEmpty) {
      return Column(
        children: [
          if (workoutsState.isLoading)
            LinearProgressIndicator(
              color: AppColors.orange,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              semanticsLabel: 'Loading',
            ),
          // The old list stays on screen when loading it again failed
          if (error != null) _buildErrorBar(context, ref, error),
          Expanded(child: _buildHistory(context, ref)),
        ],
      );
    }
    if (workoutsState.isLoading) {
      return const LoadingView();
    }
    if (error != null) {
      return ErrorView(
        message: error,
        onRetry: () => ref.read(workoutsProvider.notifier).load(),
      );
    }
    return const EmptyView(
      icon: Icons.fitness_center_rounded,
      title: 'No workouts yet',
      message: 'Record your first workout.',
    );
  }

  Widget _buildErrorBar(BuildContext context, WidgetRef ref, String message) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
          TextButton(
            onPressed: () => ref.read(workoutsProvider.notifier).load(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  /// The workouts to start, then a section for every week.
  Widget _buildHistory(BuildContext context, WidgetRef ref) {
    final planned = ref.watch(plannedWorkoutsProvider);
    final weeks = groupByWeek(
      ref.watch(doneWorkoutsProvider),
      (workout) => workout.workoutDate,
    );
    final sections = [
      if (planned.isNotEmpty) (title: 'Ready to start', workouts: planned),
      for (final week in weeks.entries)
        (title: weekTitle(week.key), workouts: week.value),
    ];

    return ListView.builder(
      // The space at the bottom keeps the add button off the last card
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
      itemCount: sections.length,
      itemBuilder: (context, index) {
        final section = sections[index];
        return WeekSection(
          title: section.title,
          workouts: section.workouts,
          onWorkoutTap: (workout) {
            context.push('/workouts/details', extra: workout);
          },
        );
      },
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: FloatingActionButton(
        heroTag: null, // other tabs have an add button too
        tooltip: 'New workout',
        elevation: 0,
        highlightElevation: 0,
        backgroundColor: AppColors.orange,
        foregroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        onPressed: () => context.push('/workouts/form'),
        child: const Icon(Icons.add_rounded, size: 32),
      ),
    );
  }
}
