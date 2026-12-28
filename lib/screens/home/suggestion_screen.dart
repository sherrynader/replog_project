import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/suggestion_rules.dart';
import '../../models/workout_exercise.dart';
import '../../widgets/exercise_pick_card.dart';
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
        child: _buildContent(context, leastTrainedMuscle(state.items), picks),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    String muscle,
    List<WorkoutExercise> picks,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        PageHeader(
          color: HomeColors.blue,
          laneColor: HomeColors.blueLane,
          height: 200,
          heading: 'Suggested workout',
          child: Text(
            dayTitle(muscle),
            style: textTheme.displaySmall?.copyWith(color: HomeColors.surface),
          ),
        ),
        Expanded(
          child: picks.isEmpty
              ? const Center(child: Text('No exercises to suggest yet.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: picks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => ExercisePickCard(pick: picks[i]),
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
