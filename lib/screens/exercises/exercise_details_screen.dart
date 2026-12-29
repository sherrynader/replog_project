import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/exercise.dart';
import '../../models/workout_exercise.dart';
import '../../notifiers/exercises_notifier.dart';
import '../../widgets/app_button.dart';
import '../workouts/workout_form_screen.dart';
import 'exercise_actions.dart';
import 'exercise_details_header.dart';
import 'exercise_info_card.dart';
import 'exercise_media.dart';
import 'exercise_record_card.dart';
import 'exercise_step_card.dart';
import 'muscle_style.dart';

/// Everything about one exercise.
class ExerciseDetailsScreen extends ConsumerWidget {
  const ExerciseDetailsScreen({super.key, required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use the newest version from the list, so an edit shows here at once.
    var current = exercise;
    for (final item in ref.watch(exercisesProvider).items) {
      if (item.id == exercise.id) current = item;
    }

    // Makes the header taller for a larger font size or a long name.
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final headerHeight = (current.name.length > 30 ? 376 : 336) * textScale;

    // White status bar icons, because the photo is darker at the top.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SingleChildScrollView(
          child: Stack(
            children: [
              // Back layer: the coloured top.
              ExerciseDetailsHeader(
                exercise: current,
                height: headerHeight,
                onBack: () => context.pop(),
              ),
              // Front layer: starts 36 higher, so the cards cover the edge.
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  headerHeight - 36,
                  20,
                  // Above the buttons or gesture line of the phone
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 24,
                  children: [
                    _buildInfoCards(current),
                    ExerciseRecordCard(exerciseId: current.id!),
                    // Only exercises with a photo or a video show this card.
                    if (current.imageUrl != null || current.videoUrl != null)
                      ExerciseMedia(exercise: current),
                    _buildSteps(context, current),
                    AppButton(
                      label: 'Start a workout with this',
                      onPressed: () => _startWorkout(context, current),
                    ),
                    // Starter exercises cannot be changed.
                    if (current.isMine) ExerciseActions(exercise: current),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Opens the workout form with this exercise already in it.
  void _startWorkout(BuildContext context, Exercise exercise) {
    context.push(
      '/workouts/form',
      extra: WorkoutFormArgs(
        suggested: [
          WorkoutExercise(
            exerciseId: exercise.id,
            exerciseName: exercise.name,
            muscleGroup: exercise.muscleGroup,
            sets: 3,
            reps: 10,
            weightKg: 0,
          ),
        ],
      ),
    );
  }

  /// Two cards next to each other: the muscle group and the equipment.
  Widget _buildInfoCards(Exercise exercise) {
    final color = muscleColor(exercise.muscleGroup);

    // IntrinsicHeight makes both cards as tall as the taller one.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(
            child: ExerciseInfoCard(
              icon: muscleIcon(exercise.muscleGroup),
              color: color,
              label: 'Muscle group',
              value: muscleGroupLabel(exercise.muscleGroup),
            ),
          ),
          Expanded(
            child: ExerciseInfoCard(
              icon: Icons.handyman_rounded,
              color: color,
              label: 'Equipment',
              value: exercise.equipment.isEmpty ? 'None' : exercise.equipment,
            ),
          ),
        ],
      ),
    );
  }

  /// The title and one numbered card for each step.
  Widget _buildSteps(BuildContext context, Exercise exercise) {
    final textTheme = Theme.of(context).textTheme;
    final steps = splitIntoSteps(exercise.instructions);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text('How to do it', style: textTheme.titleLarge),
        if (steps.isEmpty)
          Text(
            'No instructions added.',
            style: textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        for (final (index, step) in steps.indexed)
          ExerciseStepCard(
            number: index + 1,
            text: step,
            color: muscleColor(exercise.muscleGroup),
          ),
      ],
    );
  }
}
