import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/suggestion_rules.dart';
import '../../models/workout.dart';
import '../../models/workout_exercise.dart';
import '../../widgets/exercise_pick_card.dart';
import '../../widgets/muscle_sets_card.dart';
import '../../widgets/page_header.dart';
import 'data_state.dart';
import 'home_colors.dart';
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
      body: DataState(
        state: state,
        onRetry: () => ref.invalidate(sampleWorkoutsProvider),
        child: _buildContent(context, state.items, picks),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<Workout> workouts,
    List<WorkoutExercise> picks,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final muscle = leastTrainedMuscle(workouts);
    final sets = recentSets(workouts);
    final reason = suggestionReason(
      muscle,
      sets[muscle]!,
      isNewUser: workouts.isEmpty,
    );

    return Column(
      children: [
        PageHeader(
          color: HomeColors.blue,
          laneColor: HomeColors.blueLane,
          heading: 'Suggested workout',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dayTitle(muscle),
                style: textTheme.displaySmall?.copyWith(
                  color: HomeColors.surface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                reason,
                style: textTheme.bodyMedium?.copyWith(
                  color: HomeColors.blueTint,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              MuscleSetsCard(sets: sets, chosen: muscle),
              const SizedBox(height: 12),
              if (picks.isEmpty) const Text('No exercises to suggest yet.'),
              for (final pick in picks)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ExercisePickCard(
                    pick: pick,
                    last: lastDone(workouts, pick.exerciseId!),
                  ),
                ),
            ],
          ),
        ),
        if (picks.isNotEmpty)
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: FilledButton(
              // TODO: pass extra: WorkoutFormArgs(suggested: picks) once
              // Member 3's form compiles.
              onPressed: () => context.push('/workouts/form'),
              child: const Text('Use this workout'),
            ),
          ),
      ],
    );
  }
}
