import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/workout.dart';
import '../../notifiers/workouts_notifier.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_message.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/exercise_details_card.dart';
import '../../widgets/workout_details_header.dart';
import '../../widgets/workout_summary_card.dart';
import 'workout_form_screen.dart';

/// Shows one workout with all of its exercises.
class WorkoutDetailsScreen extends ConsumerStatefulWidget {
  const WorkoutDetailsScreen({super.key, required this.workout});

  final Workout workout;

  @override
  ConsumerState<WorkoutDetailsScreen> createState() =>
      _WorkoutDetailsScreenState();
}

class _WorkoutDetailsScreenState extends ConsumerState<WorkoutDetailsScreen> {
  bool _isDeleting = false;

  /// Finds the newest version of this workout in the provider, so an edit
  /// shows here at once. The one we were opened with is only a backup.
  Workout _findLatest(List<Workout> workouts) {
    for (final workout in workouts) {
      if (workout.id == widget.workout.id) return workout;
    }
    return widget.workout;
  }

  Future<void> _delete(Workout workout) async {
    final isConfirmed = await showConfirmDialog(
      context,
      title: 'Delete workout?',
      message: '${workout.title} will be deleted. You cannot undo this.',
      confirmLabel: 'Delete',
    );
    if (!isConfirmed || !mounted) return;

    setState(() => _isDeleting = true);
    final isDeleted = await ref
        .read(workoutsProvider.notifier)
        .deleteItem(workout.id!);
    if (!mounted) return;

    if (isDeleted) {
      context.pop();
      return;
    }

    setState(() => _isDeleting = false);
    final message = ref.read(workoutsProvider).error;
    showAppMessage(
      context,
      message ?? 'Could not delete the workout.',
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final workout = _findLatest(ref.watch(workoutsProvider).items);
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final headerHeight = 236 * textScale;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Stack(
                  children: [
                    WorkoutDetailsHeader(
                      workout: workout,
                      height: headerHeight,
                      onBack: () => context.pop(),
                    ),
                    // Starts 24 higher, so the first card covers the edge
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        headerHeight - 24,
                        20,
                        20,
                      ),
                      child: _buildCards(workout),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: _buildButtons(workout),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtons(Workout workout) {
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: AppButton(
            label: 'Edit workout',
            isSecondary: true,
            onPressed: _isDeleting
                ? null
                : () => context.push(
                    '/workouts/form',
                    extra: WorkoutFormArgs(existing: workout),
                  ),
          ),
        ),
        Expanded(
          child: AppButton(
            label: workout.isPlanned ? 'Start workout' : 'Do it again',
            onPressed: _isDeleting
                ? null
                : () => context.push('/workouts/live', extra: workout),
          ),
        ),
      ],
    );
  }

  Widget _buildCards(Workout workout) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkoutSummaryCard(workout: workout),
        const SizedBox(height: 24),
        Text('Exercises', style: textTheme.titleLarge),
        for (final exercise in workout.exercises)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: ExerciseDetailsCard(exercise: exercise),
          ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: _isDeleting ? null : () => _delete(workout),
          icon: const Icon(Icons.delete_outline_rounded),
          label: Text(_isDeleting ? 'Deleting...' : 'Delete workout'),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
            textStyle: textTheme.labelLarge,
            minimumSize: const Size.fromHeight(56),
          ),
        ),
      ],
    );
  }
}
