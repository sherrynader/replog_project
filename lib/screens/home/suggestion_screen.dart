import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/progress_stats.dart';
import '../../core/suggestion_rules.dart';
import '../../models/workout_exercise.dart';
import 'data_state.dart';
import 'sample_data.dart';

/// Up to 4 exercises for the least-trained muscle group.
class SuggestionScreen extends ConsumerWidget {
  const SuggestionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sampleWorkoutsProvider);
    final profile = ref.watch(sampleProfileProvider);
    final picks = suggestWorkout(
      workouts: state.items,
      library: ref.watch(sampleLibraryProvider),
      fitnessGoal: profile.fitnessGoal,
      level: profile.level,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Suggested workout')),
      body: DataState(
        state: state,
        onRetry: () => ref.invalidate(sampleWorkoutsProvider),
        child: picks.isEmpty
            ? const Center(child: Text('No exercises to suggest yet.'))
            : _buildPicks(context, picks),
      ),
    );
  }

  Widget _buildPicks(BuildContext context, List<WorkoutExercise> picks) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final pick in picks)
          Card(
            child: ListTile(
              title: Text(pick.exerciseName),
              subtitle: Text(
                '${pick.sets} sets of ${pick.reps} reps, '
                '${formatKg(pick.weightKg)} kg',
              ),
            ),
          ),
        const SizedBox(height: 16),
        FilledButton(
          // TODO: pass extra: WorkoutFormArgs(suggested: picks) once
          // Member 3's form compiles.
          onPressed: () => context.push('/workouts/form'),
          child: const Text('Use this workout'),
        ),
      ],
    );
  }
}
