import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/admin_filters.dart';
import '../../core/app_colors.dart';
import '../../core/exercise_validators.dart';
import '../../models/exercise.dart';
import '../../models/profile.dart';
import '../../notifiers/admin_dashboard_notifier.dart';
import '../../notifiers/admin_exercises_notifier.dart';
import '../../widgets/admin/exercise_photo_field.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/form_dropdown.dart';
import '../../widgets/page_header.dart';
import '../../widgets/submit_button.dart';
import '../exercises/exercise_media.dart';

/// Always offered, together with the equipment that is already in the library.
const _commonEquipment = ['Bodyweight', 'Barbell', 'Dumbbells', 'Machine'];

/// Adds a shared exercise, or edits [exercise] when one is given.
class AdminExerciseFormScreen extends ConsumerStatefulWidget {
  const AdminExerciseFormScreen({super.key, this.exercise});

  final Exercise? exercise;

  @override
  ConsumerState<AdminExerciseFormScreen> createState() =>
      _AdminExerciseFormScreenState();
}

class _AdminExerciseFormScreenState
    extends ConsumerState<AdminExerciseFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // When editing, every field starts with the saved value.
  late final _old = widget.exercise;
  late final _name = TextEditingController(text: _old?.name);
  late final _description = TextEditingController(text: _old?.description);
  late final _steps = TextEditingController(text: _old?.instructions);
  late final _imageUrl = TextEditingController(text: _old?.imageUrl);
  late final _videoUrl = TextEditingController(text: _old?.videoUrl);
  late String? _muscle = _old?.muscleGroup;
  late String? _equipment = (_old?.equipment ?? '').isEmpty
      ? null
      : _old!.equipment;
  late String _difficulty = _old?.difficulty ?? ''; // empty means not set
  Uint8List? _photo;

  bool _isBusy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Draw the preview again when a link changes
    _imageUrl.addListener(_refresh);
    _videoUrl.addListener(_refresh);
  }

  @override
  void dispose() {
    for (final field in [_name, _description, _steps, _imageUrl, _videoUrl]) {
      field.dispose();
    }
    super.dispose();
  }

  void _refresh() => setState(() {});

  /// The link that was typed, or null when it is empty or wrong.
  String? _goodLink(TextEditingController field, String? error) {
    final link = field.text.trim();
    return link.isEmpty || error != null ? null : link;
  }

  String? get _goodImage => _goodLink(
    _imageUrl,
    checkPictureLink(_imageUrl.text, saved: _old?.imageUrl),
  );

  String? get _goodVideo => _goodLink(
    _videoUrl,
    checkVideoLink(_videoUrl.text, saved: _old?.videoUrl),
  );

  Future<void> _save() async {
    // _isBusy stops a double tap from saving twice.
    if (_isBusy) return;
    if (!_formKey.currentState!.validate()) {
      setState(() => _error = 'Correct the fields in red first.');
      return;
    }
    FocusScope.of(context).unfocus(); // closes the keyboard
    setState(() {
      _isBusy = true;
      _error = null;
    });

    final exercise = Exercise(
      id: _old?.id,
      name: _name.text.trim(),
      muscleGroup: _muscle!,
      equipment: _equipment!,
      difficulty: _difficulty.isEmpty ? null : _difficulty,
      description: _description.text.trim(),
      instructions: _steps.text.trim(),
      imageUrl: _goodImage,
      videoUrl: _goodVideo,
    );
    final error = await ref
        .read(adminExercisesProvider.notifier)
        .save(exercise, photo: _photo);
    if (!mounted) return;

    if (error != null) {
      // Stay here with everything kept, so the admin can try again.
      setState(() {
        _isBusy = false;
        _error = error;
      });
      return;
    }
    ref.invalidate(adminDashboardProvider); // the totals have changed
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${exercise.name} was saved for every user.')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            PageHeader(
              color: AppColors.ink,
              laneColor: AppColors.inkLane,
              heading: _old == null ? 'Add exercise' : 'Edit exercise',
              child: Text(
                'Every user will see it in the Exercise Library.',
                style: textTheme.bodyLarge?.copyWith(color: AppColors.blueTint),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                // After an error, check again while the admin corrects it.
                autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [
                    ..._buildDetails(),
                    Text('Demonstration', style: textTheme.titleLarge),
                    ..._buildMedia(),
                    SubmitButton(
                      label: _old == null ? 'Add exercise' : 'Save changes',
                      isBusy: _isBusy,
                      error: _error,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDetails() {
    final library = ref.watch(adminExercisesProvider).items;
    final others = [
      for (final item in library)
        if (item.id != _old?.id) item,
    ];
    final equipment = {
      ..._commonEquipment,
      ...equipmentChoices(library),
      ?_equipment,
    }.toList()..sort();

    return [
      AppTextField(
        label: 'Name',
        controller: _name,
        hint: 'For example, Goblet squat',
        validator: (text) => checkExerciseName(text, others),
      ),
      FormDropdown<String?>(
        label: 'Muscle group',
        value: _muscle,
        items: {
          for (final muscle in muscleGroups) muscle: muscleGroupLabel(muscle),
        },
        validator: (value) => value == null ? 'Choose a muscle group.' : null,
        onChanged: (value) => setState(() => _muscle = value),
      ),
      FormDropdown<String?>(
        label: 'Equipment',
        value: _equipment,
        items: {for (final name in equipment) name: name},
        validator: (value) => value == null
            ? 'Choose the equipment, or Bodyweight for none.'
            : null,
        onChanged: (value) => setState(() => _equipment = value),
      ),
      FormDropdown<String>(
        label: 'Difficulty (optional)',
        value: _difficulty,
        items: const {'': 'Not set', ...fitnessLevels},
        onChanged: (value) => setState(() => _difficulty = value),
      ),
      AppTextField(
        label: 'Description (optional)',
        controller: _description,
        hint: 'What is this exercise good for?',
        keyboardType: TextInputType.multiline,
        maxLines: 3,
        validator: (text) =>
            (text ?? '').length > 300 ? 'Use 300 characters or fewer.' : null,
      ),
      AppTextField(
        label: 'Instructions, one step on each line',
        controller: _steps,
        hint: 'Stand with your feet apart.\nLower your hips slowly.',
        keyboardType: TextInputType.multiline,
        maxLines: 6,
        validator: checkInstructions,
      ),
    ];
  }

  List<Widget> _buildMedia() {
    final image = _goodImage;
    final video = _goodVideo;

    return [
      ExercisePhotoField(
        photo: _photo,
        onChanged: (photo) => setState(() => _photo = photo),
      ),
      // An uploaded photo takes the place of the link
      if (_photo == null)
        AppTextField(
          label: 'Or a link to a photo or GIF',
          controller: _imageUrl,
          hint: 'https://...',
          keyboardType: TextInputType.url,
          validator: (text) => checkPictureLink(text, saved: _old?.imageUrl),
        ),
      AppTextField(
        label: 'Link to a video (optional)',
        controller: _videoUrl,
        hint: 'https://... .mp4',
        keyboardType: TextInputType.url,
        validator: (text) => checkVideoLink(text, saved: _old?.videoUrl),
      ),
      // The same card that users see, so the admin can check it first
      if (video != null || (image != null && _photo == null))
        ExerciseMedia(
          key: ValueKey('$image $video ${_photo != null}'),
          exercise: Exercise(
            name: 'Preview',
            muscleGroup: _muscle ?? muscleGroups.first,
            imageUrl: _photo == null ? image : null,
            videoUrl: video,
          ),
        ),
    ];
  }
}
