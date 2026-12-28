import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../models/exercise.dart';
import 'exercise_details_header.dart';
import 'exercise_info_card.dart';
import 'exercise_step_card.dart';
import 'muscle_style.dart';

/// Everything about one exercise.
class ExerciseDetailsScreen extends StatelessWidget {
  const ExerciseDetailsScreen({super.key, required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    // Makes the header taller when the user chose a larger font size.
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final headerHeight = 320 * textScale;

    // Dark status bar icons, because the header has a light colour.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SingleChildScrollView(
          child: Stack(
            children: [
              // Back layer: the coloured top.
              ExerciseDetailsHeader(
                exercise: exercise,
                height: headerHeight,
                onBack: () => context.pop(),
              ),
              // Front layer: starts 36 higher, so the cards cover the edge.
              Padding(
                padding: EdgeInsets.fromLTRB(20, headerHeight - 36, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildInfoCards(),
                    const SizedBox(height: 24),
                    _buildSteps(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Two cards next to each other: the muscle group and the equipment.
  Widget _buildInfoCards() {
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
  Widget _buildSteps(BuildContext context) {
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
            style: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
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
