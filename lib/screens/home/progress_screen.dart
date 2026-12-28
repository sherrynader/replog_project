import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_dates.dart';
import '../../core/progress_stats.dart';
import '../../models/workout.dart';
import '../../notifiers/weight_notifier.dart';
import '../../widgets/stat_list.dart';
import 'data_state.dart';
import 'sample_data.dart';
import 'weight_entry_sheet.dart';

/// Six weeks of workouts and minutes, the weights and the best lifts.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sampleWorkoutsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: DataState(
        state: state,
        onRetry: () => ref.invalidate(sampleWorkoutsProvider),
        child: _buildLists(context, ref, state.items),
      ),
    );
  }

  Widget _buildLists(
    BuildContext context,
    WidgetRef ref,
    List<Workout> workouts,
  ) {
    final weeks = weeklyStats(workouts, ref.watch(sampleActivitiesProvider));
    final weights = ref.watch(weightLogsProvider).items;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        StatList(
          title: 'Workouts per week',
          rows: [
            for (final week in weeks)
              (
                label: formatDate(week.weekStart),
                value: '${week.workoutCount}',
              ),
          ],
        ),
        StatList(
          title: 'Minutes per week',
          rows: [
            for (final week in weeks)
              (label: formatDate(week.weekStart), value: '${week.minutes} min'),
          ],
        ),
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
        StatList(
          title: 'Best lifts',
          emptyText: 'Record a workout with weights to see these.',
          rows: [
            for (final lift in bestLifts(workouts))
              (
                label: lift.exerciseName,
                value: '${formatKg(lift.weightKg)} kg',
              ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => showWeightEntrySheet(context),
          child: const Text('Add weight'),
        ),
      ],
    );
  }
}
