import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/exercise.dart';
import '../../models/workout.dart';
import '../../models/workout_exercise.dart';
import '../../notifiers/workouts_notifier.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_message.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/choice_pills.dart';
import '../../widgets/exercise_entry_card.dart';
import '../../widgets/number_wheel_picker.dart';
import '../../widgets/workout_form_header.dart';
import 'exercise_entry.dart';

/// What the workout form can be opened with: a saved workout to edit, or
/// suggested exercises for a new workout. Both are null for an empty form.
class WorkoutFormArgs {
  const WorkoutFormArgs({this.existing, this.suggested, this.title = ''});

  final Workout? existing;
  final List<WorkoutExercise>? suggested;

  /// The name of a suggested workout, such as Leg day. The user can change it.
  final String title;
}

/// The form for a new workout, an edited workout or a suggested workout.
class WorkoutFormScreen extends ConsumerStatefulWidget {
  const WorkoutFormScreen({super.key, this.args});

  final WorkoutFormArgs? args;

  @override
  ConsumerState<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends ConsumerState<WorkoutFormScreen> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final List<ExerciseEntry> _entries = [];

  DateTime _date = DateTime.now();
  int _durationMin = durationRange.initial.toInt();
  String? _headerError;
  String? _exercisesError;
  bool _isSaving = false;

  /// Saved for later, and not done yet. A done workout cannot go back.
  late bool _isPlanned = _existing?.isPlanned ?? true;

  Workout? get _existing => widget.args?.existing;

  /// Asks when the workout is, except for one that is done already.
  bool get _canPlan => _existing?.isPlanned ?? true;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.args?.title ?? '';

    final existing = _existing;
    if (existing != null) {
      _titleController.text = existing.title;
      if (!existing.isPlanned) _durationMin = existing.durationMin;
      _notesController.text = existing.notes ?? '';
      _date = existing.workoutDate;
    }

    final exercises = existing?.exercises ?? widget.args?.suggested ?? [];
    for (final exercise in exercises) {
      _entries.add(ExerciseEntry.fromExercise(exercise));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(), // no future dates
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  Future<void> _pickDuration() async {
    final picked = await showNumberWheel(
      context,
      title: 'Workout duration',
      unit: 'min',
      range: durationRange,
      value: _durationMin.toDouble(),
    );
    if (picked == null || !mounted) return; // cancelled
    setState(() => _durationMin = picked.toInt());
  }

  Future<void> _addExercise() async {
    final exercise = await context.push<Exercise>('/exercises/picker');

    // null means the user went back without choosing
    if (exercise == null || !mounted) return;

    setState(() {
      _entries.add(
        ExerciseEntry(
          exerciseId: exercise.id,
          exerciseName: exercise.name,
          muscleGroup: exercise.muscleGroup,
          sets: setsRange.initial.toInt(),
          reps: repsRange.initial.toInt(),
          weightKg: weightRange.initial,
          isNew: true,
        ),
      );
      _exercisesError = null;
    });
  }

  void _removeExercise(ExerciseEntry entry) {
    setState(() => _entries.remove(entry));
  }

  /// Checks the fields in the header. Returns the first problem, or null.
  String? _checkHeader() {
    if (_titleController.text.trim().isEmpty) return 'Enter a workout title';
    if (_date.isAfter(DateTime.now())) return 'The date is in the future';
    return null;
  }

  /// Shows every problem in the form. Returns true when there are none.
  bool _validate() {
    setState(() {
      _headerError = _checkHeader();
      _exercisesError = _entries.isEmpty ? 'Add at least one exercise' : null;
    });

    return _headerError == null && _exercisesError == null;
  }

  Workout _buildWorkout() {
    final notes = _notesController.text.trim();
    final List<WorkoutExercise> exercises = [];
    for (final entry in _entries) {
      exercises.add(entry.toExercise());
    }

    return Workout(
      id: _existing?.id,
      title: _titleController.text.trim(),
      // Editing a plan keeps the day it was made
      workoutDate: _isPlanned
          ? _existing?.workoutDate ?? DateTime.now()
          : _date,
      durationMin: _isPlanned ? 0 : _durationMin,
      notes: notes.isEmpty ? null : notes,
      exercises: exercises,
    );
  }

  Future<void> _save() async {
    if (_isSaving) return; // ignores a second tap
    FocusScope.of(context).unfocus();

    if (!_validate()) {
      showAppMessage(context, 'Please check the marked fields.', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    final notifier = ref.read(workoutsProvider.notifier);
    final workout = _buildWorkout();

    final bool isSaved;
    if (_existing == null) {
      isSaved = await notifier.addItem(workout);
    } else {
      isSaved = await notifier.editItem(workout);
    }
    if (!mounted) return;

    if (isSaved) {
      if (_isPlanned) {
        showAppMessage(
          context,
          'Saved to your workouts. Open it to start.',
          isAboveAddButton: true,
        );
      }
      context.pop(true); // tells the suggestion page to close too
      return;
    }

    // Stay on the form, so nothing the user typed is lost
    setState(() => _isSaving = false);
    showAppMessage(
      context,
      ref.read(workoutsProvider).error ?? 'Could not save the workout.',
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    // An error message needs one more line in the header
    final headerHeight = (_headerError == null ? 236 : 260) * textScale;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        // Here and not in the body, so messages show above the button
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: AppButton(
            label: 'Save workout',
            isLoading: _isSaving,
            onPressed: _save,
          ),
        ),
        body: SingleChildScrollView(
          child: Stack(
            children: [
              WorkoutFormHeader(
                heading: _existing == null ? 'New workout' : 'Edit workout',
                height: headerHeight,
                titleController: _titleController,
                date: _date,
                durationMin: _durationMin,
                isPlanned: _isPlanned,
                error: _headerError,
                onDateTap: _pickDate,
                onDurationTap: _pickDuration,
                onBack: _isSaving ? null : () => context.pop(),
                onChanged: () => setState(() => _headerError = null),
              ),
              // Starts 24 higher, so the first card covers the edge
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  headerHeight - (_canPlan || _entries.isEmpty ? -20 : 24),
                  20,
                  20,
                ),
                child: _buildFields(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The exercise cards, the add button and the notes.
  /// This is a Column and not a ListView.builder, because a ListView removes
  /// cards that are off the screen, which would stop and close their videos.
  Widget _buildFields() {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_canPlan) ...[
          ChoicePills(
            title: 'When is this workout?',
            choices: const {'later': 'I will do it', 'done': 'Already done'},
            selected: _isPlanned ? 'later' : 'done',
            onSelect: (value) => setState(() => _isPlanned = value == 'later'),
          ),
          const SizedBox(height: 16),
        ],
        for (final entry in _entries)
          Padding(
            key: ObjectKey(entry),
            padding: const EdgeInsets.only(bottom: 12),
            child: ExerciseEntryCard(
              entry: entry,
              onRemove: _isSaving ? null : () => _removeExercise(entry),
            ),
          ),
        OutlinedButton.icon(
          onPressed: _isSaving ? null : _addExercise,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add exercise'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.primary,
            textStyle: textTheme.labelLarge,
            minimumSize: const Size.fromHeight(56),
            side: BorderSide(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        if (_exercisesError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _exercisesError!,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Notes (optional)',
          controller: _notesController,
          maxLines: 3,
        ),
      ],
    );
  }
}
