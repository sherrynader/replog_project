import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_colors.dart';
import '../core/app_dates.dart';
import '../core/validators.dart';
import '../models/profile.dart';
import '../notifiers/profile_notifier.dart';
import 'choice_pills.dart';
import 'photo_source_sheet.dart';
import 'profile_avatar.dart';
import 'submit_button.dart';

/// The fields of Edit profile. Nothing is saved until Save is tapped.
class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({super.key, required this.profile});

  final Profile profile;

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _heightController = TextEditingController();
  DateTime? _birthDate;
  String? _goal;
  String? _level;
  Uint8List? _newPhoto;
  bool _isBusy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    _nameController.text = profile.fullName;
    _heightController.text = profile.heightCm?.toString() ?? '';
    _birthDate = profile.birthDate;
    _goal = profile.fitnessGoal;
    _level = profile.level;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final source = await showPhotoSourceSheet(context);
    if (source == null) return;

    try {
      // A smaller photo uploads faster
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 80,
      );
      if (file == null) return; // no photo chosen, so keep the old one

      final photo = await file.readAsBytes();
      if (mounted) setState(() => _newPhoto = photo);
    } catch (error) {
      debugPrint('Picking a photo failed: $error');
      if (!mounted) return;
      setState(() => _error = 'Could not open the camera or photos.');
    }
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null && mounted) setState(() => _birthDate = picked);
  }

  Future<void> _save() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });

    final profile = Profile(
      id: widget.profile.id,
      fullName: _nameController.text.trim(),
      birthDate: _birthDate,
      heightCm: int.tryParse(_heightController.text),
      fitnessGoal: _goal,
      level: _level,
      avatarUrl: widget.profile.avatarUrl,
    );
    final error = await ref
        .read(profileProvider.notifier)
        .save(profile, photo: _newPhoto);
    if (!mounted) return;

    if (error == null && context.canPop()) {
      context.pop();
      return;
    }
    setState(() {
      _isBusy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      // A mistake disappears as soon as it is corrected
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ProfileAvatar(profile: widget.profile, newPhoto: _newPhoto),
          ),
          Center(
            child: TextButton.icon(
              onPressed: _isBusy ? null : _pickPhoto,
              icon: const Icon(Icons.photo_camera_rounded),
              label: const Text('Change photo'),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            validator: checkName,
            decoration: const InputDecoration(labelText: 'Full name'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _heightController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            validator: checkHeight,
            decoration: const InputDecoration(
              labelText: 'Height',
              suffixText: 'cm',
            ),
          ),
          const SizedBox(height: 12),
          _buildBirthDate(),
          const SizedBox(height: 24),
          ChoicePills(
            title: 'Goal',
            choices: fitnessGoals,
            selected: _goal,
            onSelect: (value) => setState(() => _goal = value),
          ),
          const SizedBox(height: 16),
          ChoicePills(
            title: 'Level',
            choices: fitnessLevels,
            selected: _level,
            onSelect: (value) => setState(() => _level = value),
          ),
          const SizedBox(height: 24),
          SubmitButton(
            label: 'Save profile',
            isBusy: _isBusy,
            error: _error,
            onPressed: _save,
          ),
        ],
      ),
    );
  }

  /// Looks like the other fields, but opens a calendar.
  Widget _buildBirthDate() {
    final date = _birthDate;

    return Semantics(
      button: true,
      child: InkWell(
        onTap: _pickBirthDate,
        borderRadius: BorderRadius.circular(18),
        child: InputDecorator(
          isEmpty: date == null,
          decoration: const InputDecoration(
            labelText: 'Birth date',
            suffixIcon: Icon(
              Icons.calendar_today_rounded,
              color: AppColors.muted,
            ),
          ),
          // The empty text keeps the field as tall as the others
          child: Text(date == null ? '' : formatDate(date)),
        ),
      ),
    );
  }
}
