import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/live_workout.dart';
import '../../models/workout.dart';
import '../../notifiers/workouts_notifier.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_message.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/live_exercise_card.dart';
import '../home/home_header.dart';

/// The running workout: a timer, and every exercise to mark while doing it.
/// Nothing is saved until Finish is tapped.
class LiveWorkoutScreen extends ConsumerStatefulWidget {
  const LiveWorkoutScreen({super.key, required this.workout});

  final Workout workout;

  @override
  ConsumerState<LiveWorkoutScreen> createState() => _LiveWorkoutScreenState();
}

class _LiveWorkoutScreenState extends ConsumerState<LiveWorkoutScreen> {
  late final List<LiveExercise> _exercises = [
    for (final exercise in widget.workout.exercises) LiveExercise(exercise),
  ];

  /// Draws the screen again every second, so the time moves.
  late final Timer _ticker;

  /// When the timer was started or resumed, or null while it is paused.
  DateTime? _startedAt = DateTime.now();

  /// The time before the last pause.
  Duration _before = Duration.zero;
  bool _isSaving = false;

  /// Counts from the clock and not from the ticks, so the time stays right
  /// when the phone's screen was off.
  Duration get _time {
    final startedAt = _startedAt;
    if (startedAt == null) return _before;
    return _before + DateTime.now().difference(startedAt);
  }

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_startedAt != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel(); // a running timer would keep this screen in memory
    super.dispose();
  }

  void _togglePause() {
    setState(() {
      _before = _time;
      _startedAt = _startedAt == null ? DateTime.now() : null;
    });
  }

  Future<void> _leave() async {
    if (_isSaving) return;
    final isConfirmed = await showConfirmDialog(
      context,
      title: 'Leave this workout?',
      message: 'Your time and marked sets will be lost.',
      confirmLabel: 'Leave',
    );
    if (isConfirmed && mounted) context.pop();
  }

  Future<void> _finish() async {
    if (_isSaving) return; // ignores a second tap

    final time = _time; // before the question, so waiting does not count
    final skipped = skippedNames(_exercises);
    if (skipped.length == _exercises.length) {
      showAppMessage(context, 'Mark at least one set first.', isError: true);
      return;
    }
    if (skipped.isNotEmpty) {
      final isConfirmed = await showConfirmDialog(
        context,
        title: 'Finish workout?',
        message: 'Saved as skipped: ${skipped.join(', ')}.',
        confirmLabel: 'Finish',
      );
      if (!isConfirmed || !mounted) return;
    }

    setState(() => _isSaving = true);
    final notifier = ref.read(workoutsProvider.notifier);
    final workout = finishedWorkout(widget.workout, _exercises, time);
    final isSaved = workout.id == null
        ? await notifier.addItem(workout)
        : await notifier.editItem(workout);
    if (!mounted) return;

    if (isSaved) {
      showAppMessage(
        context,
        'Well done! Saved ${workout.durationMin} min.',
        isAboveAddButton: true,
      );
      context.pop();
      return;
    }
    // Stay here, so nothing the user marked is lost
    setState(() => _isSaving = false);
    showAppMessage(
      context,
      ref.read(workoutsProvider).error ?? 'Could not save the workout.',
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // the phone's back button asks first
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        // Here and not in the body, so messages show above the button
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: AppButton(
            label: 'Finish workout',
            isLoading: _isSaving,
            onPressed: _finish,
          ),
        ),
        body: Column(
          children: [
            _buildHeader(), // stays on top, so the time is always visible
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  for (final exercise in _exercises)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LiveExerciseCard(
                        exercise: exercise,
                        onChange: (change) {
                          if (!_isSaving) setState(change);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final textTheme = Theme.of(context).textTheme;
    final isPaused = _startedAt == null;
    final done = _exercises.where((exercise) => exercise.isFinished).length;

    return HomeHeader(
      color: AppColors.ink,
      laneColor: AppColors.inkLane,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _buildButton(Icons.close_rounded, 'Leave workout', _leave),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.workout.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    color: AppColors.surface,
                  ),
                ),
              ),
              _buildButton(
                isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                isPaused ? 'Resume' : 'Pause',
                _togglePause,
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatTimer(_time),
              style: textTheme.displayLarge?.copyWith(
                color: AppColors.surface,
                // Every digit is equally wide, so the time does not shake
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: done / _exercises.length,
            color: AppColors.orange,
            backgroundColor: AppColors.inkLane,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            isPaused
                ? 'Paused'
                : '$done of ${_exercises.length} exercises finished',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.blueTint),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(IconData icon, String tooltip, VoidCallback onPressed) {
    return IconButton(
      onPressed: _isSaving ? null : onPressed,
      tooltip: tooltip,
      icon: Icon(icon),
      color: AppColors.surface,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.inkLane,
        fixedSize: const Size(48, 48),
      ),
    );
  }
}
