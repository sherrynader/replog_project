import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/equipment_rules.dart';
import '../../core/suggestion_rules.dart';
import '../../models/workout.dart';
import '../../models/workout_exercise.dart';
import '../../notifiers/activities_notifier.dart';
import '../../notifiers/equipment_notifier.dart';
import '../../notifiers/exercises_notifier.dart';
import '../../notifiers/my_equipment_notifier.dart';
import '../../notifiers/profile_notifier.dart';
import '../../notifiers/workouts_notifier.dart';
import '../../widgets/app_button.dart';
import '../../widgets/choice_pills.dart';
import '../../widgets/equipment_picker.dart';
import '../../widgets/exercise_pick_card.dart';
import '../../widgets/muscle_sets_card.dart';
import '../../widgets/page_header.dart';
import '../workouts/workout_form_screen.dart';
import 'dashboard_data.dart';
import 'data_state.dart';

/// Up to 4 exercises for the least-trained muscle group, or the one tapped.
class SuggestionScreen extends ConsumerStatefulWidget {
  const SuggestionScreen({super.key, this.muscle});

  /// The muscle to open with, or null for the least-trained one.
  final String? muscle;

  @override
  ConsumerState<SuggestionScreen> createState() => _SuggestionScreenState();
}

class _SuggestionScreenState extends ConsumerState<SuggestionScreen> {
  /// The tapped muscle, or null to show the suggestion.
  late String? _picked = widget.muscle;

  /// Exercises swapped out on this visit.
  List<String> _skipped = const [];

  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Shows the tapped muscle's exercises, which are back at the top.
  void _pick(String muscle) {
    setState(() => _picked = muscle);
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final workouts = ref.watch(workoutsProvider);
    final state = combinedState([
      workouts,
      ref.watch(exercisesProvider),
      ref.watch(activitiesProvider),
    ]);

    return Scaffold(
      body: DataState(
        state: state,
        onRetry: () {
          ref.read(workoutsProvider.notifier).load();
          ref.read(exercisesProvider.notifier).load();
          ref.read(activitiesProvider.notifier).load();
        },
        child: _buildContent(ref.watch(doneWorkoutsProvider)),
      ),
    );
  }

  Widget _buildContent(List<Workout> workouts) {
    // Null while loading, which gives the beginner and stay fit numbers
    final profile = ref.watch(profileProvider);
    final sets = recentSets(workouts);
    final cardio = recentCardio(ref.watch(activitiesProvider).items);
    final library = ref.watch(exerciseChoicesProvider);
    final suggested = leastTrainedMuscle(
      workouts,
      cardio: cardio,
      library: library,
    );
    final muscle = _picked ?? suggested;
    final picks = suggestWorkout(
      workouts: workouts,
      library: library,
      fitnessGoal: profile?.fitnessGoal,
      level: profile?.level,
      muscle: muscle,
      skipped: _skipped,
    );
    // Only with a fifth exercise is there anything to swap to
    final canSwap =
        library.where((item) => item.muscleGroup == muscle).length > 4;
    final reason = muscle == suggested
        ? suggestionReason(
            muscle,
            sets[muscle]!,
            isNewUser: workouts.isEmpty,
            daysSince: daysSinceTrained(workouts, muscle),
            resting: skippedResting(workouts, muscle),
            legsRestAfter: legsRestAfter(workouts, cardio),
          )
        : choiceReason(muscle, sets[muscle]!, after: cardio);

    return Column(
      children: [
        Expanded(
          // The header scrolls too, so large text never runs out of room
          child: ListView(
            controller: _scroll,
            padding: EdgeInsets.zero,
            children: [
              _buildHeader(muscle, reason),
              Padding(
                padding: const EdgeInsets.all(20),
                child: _buildCards(
                  workouts,
                  sets,
                  suggested,
                  muscle,
                  picks,
                  canSwap
                      ? (id) => setState(
                          () => _skipped = swapOut(_skipped, id, library),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
        if (picks.isNotEmpty) _buildButton(muscle, picks),
      ],
    );
  }

  Widget _buildCards(
    List<Workout> workouts,
    Map<String, int> sets,
    String suggested,
    String muscle,
    List<WorkoutExercise> picks,
    ValueChanged<String>? onSwap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The workout comes first: it is what the user opened the screen for
        _buildPlace(muscle, picks.length),
        const SizedBox(height: 12),
        for (final pick in picks)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ExercisePickCard(
              pick: pick,
              last: lastDone(workouts, pick.exerciseId!),
              isHold:
                  exerciseKind(pick.exerciseName, muscle) == ExerciseKind.hold,
              onSwap: onSwap == null ? null : () => onSwap(pick.exerciseId!),
            ),
          ),
        // Full movement matters, and training to failure does not (41843416)
        if (picks.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Use the full movement and stop with a rep or two to spare.',
            ),
          ),
        MuscleSetsCard(
          sets: sets,
          suggested: suggested,
          selected: muscle,
          onSelect: _pick,
        ),
      ],
    );
  }

  Widget _buildPlace(String muscle, int count) {
    final place = ref.watch(equipmentProvider);
    final mine = ref.watch(myEquipmentProvider);
    final note = equipmentNote(
      muscle,
      count,
      hasAll: mine.length == equipmentNames.length,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoicePills(
          title: 'Where are you training?',
          choices: const {'gym': 'Gym', 'home': 'Home'},
          selected: place,
          onSelect: (chosen) {
            // Swaps were picked from the other list
            setState(() => _skipped = const []);
            ref.read(equipmentProvider.notifier).choose(chosen);
          },
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => showEquipmentSheet(context),
            icon: const Icon(Icons.tune_rounded),
            label: Text('My equipment: ${equipmentText(mine)}'),
          ),
        ),
        if (note != null) Text(note),
      ],
    );
  }

  Widget _buildHeader(String muscle, String reason) {
    final textTheme = Theme.of(context).textTheme;

    return PageHeader(
      color: AppColors.blue,
      laneColor: AppColors.blueLane,
      heading: 'Suggested workout',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dayTitle(muscle),
            style: textTheme.displaySmall?.copyWith(color: AppColors.surface),
          ),
          const SizedBox(height: 4),
          Text(
            reason,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.blueTint),
          ),
        ],
      ),
    );
  }

  /// Opens the form with the exercises and the name filled in.
  Future<void> _use(String muscle, List<WorkoutExercise> picks) async {
    // Keeps this muscle, because saving a workout changes the suggestion
    setState(() => _picked = muscle);
    final isSaved = await context.push<bool>(
      '/workouts/form',
      extra: WorkoutFormArgs(suggested: picks, title: dayTitle(muscle)),
    );
    // The workout is ready, so go back instead of suggesting one more
    if (isSaved == true && mounted) context.pop();
  }

  Widget _buildButton(String muscle, List<WorkoutExercise> picks) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: AppButton(
        label: 'Use this workout',
        onPressed: () => _use(muscle, picks),
      ),
    );
  }
}
