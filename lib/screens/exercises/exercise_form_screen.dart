import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/exercise.dart';
import '../../notifiers/exercises_notifier.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_message.dart';
import '../../widgets/app_text_field.dart';
import 'exercise_form_header.dart';
import 'muscle_form_field.dart';

/// Adds a new exercise, or edits [exercise] when one is given.
class ExerciseFormScreen extends ConsumerStatefulWidget {
  const ExerciseFormScreen({super.key, this.exercise});

  final Exercise? exercise;

  @override
  ConsumerState<ExerciseFormScreen> createState() => _ExerciseFormScreenState();
}

class _ExerciseFormScreenState extends ConsumerState<ExerciseFormScreen> {
  // The key lets _save() ask the Form to check every field.
  final _formKey = GlobalKey<FormState>();

  // Each controller holds the text of one field. When editing, it starts
  // with the saved text.
  late final _name = TextEditingController(text: widget.exercise?.name);
  late final _equipment = TextEditingController(
    text: widget.exercise?.equipment,
  );
  late final _instructions = TextEditingController(
    text: widget.exercise?.instructions,
  );
  late String? _muscle = widget.exercise?.muscleGroup;

  bool _isSaving = false;

  @override
  void dispose() {
    _name.dispose();
    _equipment.dispose();
    _instructions.dispose();
    super.dispose();
  }

  String? _checkName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Enter a name.';
    if (name.length > 40) return 'Use 40 characters or fewer.';
    return null; // null means the name is fine
  }

  Future<void> _save() async {
    // Shows the error messages and stops when something is wrong.
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus(); // closes the keyboard
    setState(() => _isSaving = true);

    final exercise = Exercise(
      id: widget.exercise?.id,
      userId: widget.exercise?.userId,
      name: _name.text.trim(),
      muscleGroup: _muscle!,
      equipment: _equipment.text.trim(),
      instructions: _instructions.text.trim(),
    );

    final notifier = ref.read(exercisesProvider.notifier);
    final isSaved = widget.exercise == null
        ? await notifier.addItem(exercise)
        : await notifier.editItem(exercise);

    if (!mounted) return; // the user left the screen while we waited
    if (isSaved) {
      context.pop();
      return;
    }

    // Stay here with the text kept, so the user can try again.
    setState(() => _isSaving = false);
    showAppMessage(
      context,
      'Could not save the exercise. Try again.',
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.exercise != null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SingleChildScrollView(
          child: Column(
            children: [
              ExerciseFormHeader(
                title: isEditing ? 'Edit exercise' : 'Add exercise',
                muscle: _muscle,
                onBack: () => context.pop(),
              ),
              // Keeps the button above the buttons or gesture line of the phone
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    // After an error, check again while the user corrects it.
                    autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                    child: _buildFields(isEditing),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFields(bool isEditing) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        AppTextField(
          label: 'Name',
          controller: _name,
          hint: 'For example, Goblet squat',
          validator: _checkName,
        ),
        MuscleFormField(
          initialValue: _muscle,
          onChanged: (muscle) => setState(() => _muscle = muscle),
        ),
        AppTextField(
          label: 'Equipment (optional)',
          controller: _equipment,
          hint: 'For example, Dumbbell',
        ),
        AppTextField(
          label: 'Instructions (optional)',
          controller: _instructions,
          hint: 'Each sentence becomes one step.',
          keyboardType: TextInputType.multiline,
          maxLines: 5,
        ),
        AppButton(
          label: isEditing ? 'Save changes' : 'Add exercise',
          isLoading: _isSaving,
          onPressed: _save,
        ),
      ],
    );
  }
}
