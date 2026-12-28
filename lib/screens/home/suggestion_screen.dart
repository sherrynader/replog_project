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

/// Up to 4 exercises for the least-trained muscle group, or the one tapped.
class SuggestionScreen extends ConsumerStatefulWidget {
  const SuggestionScreen({super.key});

  @override
  ConsumerState<SuggestionScreen> createState() => _SuggestionScreenState();
}

class _SuggestionScreenState extends ConsumerState<SuggestionScreen> {
  /// The tapped muscle, or null to show the suggestion.
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sampleWorkoutsProvider);

    return Scaffold(
      body: DataState(
        state: state,
        onRetry: () => ref.invalidate(sampleWorkoutsProvider),
        child: _buildContent(state.items),
      ),
    );
  }

  Widget _buildContent(List<Workout> workouts) {
    final profile = ref.watch(sampleProfileProvider);
    final sets = recentSets(workouts);
    final suggested = leastTrainedMuscle(workouts);
    final muscle = _picked ?? suggested;
    final picks = suggestWorkout(
      workouts: workouts,
      library: ref.watch(sampleLibraryProvider),
      fitnessGoal: profile.fitnessGoal,
      level: profile.level,
      muscle: muscle,
    );
    final reason = muscle == suggested
        ? suggestionReason(
            muscle,
            sets[muscle]!,
            isNewUser: workouts.isEmpty,
            daysSince: daysSinceTrained(workouts, muscle),
          )
        : choiceReason(muscle, sets[muscle]!);

    return Column(
      children: [
        _buildHeader(muscle, reason),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              MuscleSetsCard(
                sets: sets,
                suggested: suggested,
                selected: muscle,
                onSelect: (tapped) => setState(() => _picked = tapped),
              ),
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
        if (picks.isNotEmpty) _buildButton(picks),
      ],
    );
  }

  Widget _buildHeader(String muscle, String reason) {
    final textTheme = Theme.of(context).textTheme;

    return PageHeader(
      color: HomeColors.blue,
      laneColor: HomeColors.blueLane,
      heading: 'Suggested workout',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dayTitle(muscle),
            style: textTheme.displaySmall?.copyWith(color: HomeColors.surface),
          ),
          const SizedBox(height: 4),
          Text(
            reason,
            style: textTheme.bodyMedium?.copyWith(color: HomeColors.blueTint),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(List<WorkoutExercise> picks) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: FilledButton(
        // TODO: pass extra: WorkoutFormArgs(suggested: picks) once
        // Member 3's form compiles.
        onPressed: () => context.push('/workouts/form'),
        child: const Text('Use this workout'),
      ),
    );
  }
}
