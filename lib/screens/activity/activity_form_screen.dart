import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_dates.dart';
import '../../core/progress_stats.dart';
import '../../models/activity.dart';
import '../../notifiers/activities_notifier.dart';
import '../../widgets/activity_page_header.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_message.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/form_dropdown.dart';

/// Adds a new activity, or edits [activity] when one is given.
class ActivityFormScreen extends ConsumerStatefulWidget {
  const ActivityFormScreen({super.key, this.activity});

  final Activity? activity;

  @override
  ConsumerState<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends ConsumerState<ActivityFormScreen> {
  // The key lets _save() ask the Form to check every field.
  final _formKey = GlobalKey<FormState>();
  final _durationController = TextEditingController();
  final _distanceController = TextEditingController();

  ActivityType _type = ActivityType.walk;
  DateTime _date = DateTime.now();
  bool _isBusy = false; // ignores a second tap while saving

  @override
  void initState() {
    super.initState();

    final existing = widget.activity;
    if (existing != null) {
      final distance = existing.distanceKm;
      _type = existing.type;
      _date = existing.activityDate;
      _durationController.text = '${existing.durationMin}';
      _distanceController.text = distance == null ? '' : formatKg(distance);
    }
  }

  @override
  void dispose() {
    _durationController.dispose();
    _distanceController.dispose();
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

  /// The distance is optional, so an empty field is fine.
  String? _checkDistanceText(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;

    final km = double.tryParse(text);
    if (km == null) return 'Enter a number, such as 3.4.';
    return checkDistance(km);
  }

  Future<void> _save() async {
    // Shows the error messages and stops when something is wrong.
    if (!_formKey.currentState!.validate()) return;

    final existing = widget.activity;
    final activity = Activity(
      id: existing?.id,
      userId: existing?.userId,
      type: _type,
      durationMin: int.parse(_durationController.text.trim()),
      // tryParse gives null for an empty field
      distanceKm: double.tryParse(_distanceController.text.trim()),
      activityDate: _date,
    );

    final notifier = ref.read(activitiesProvider.notifier);
    await _run(
      () => existing == null
          ? notifier.addItem(activity)
          : notifier.editItem(activity),
    );
  }

  Future<void> _delete() async {
    final isConfirmed = await showConfirmDialog(
      context,
      title: 'Delete activity?',
      message: 'You cannot undo this.',
      confirmLabel: 'Delete',
    );
    if (!isConfirmed || !mounted) return;

    await _run(
      () => ref
          .read(activitiesProvider.notifier)
          .deleteItem(widget.activity!.id!),
    );
  }

  /// Closes the form when [change] succeeds, else shows why it did not.
  Future<void> _run(Future<bool> Function() change) async {
    FocusScope.of(context).unfocus(); // closes the keyboard
    setState(() => _isBusy = true);

    final isDone = await change();
    if (!mounted) return; // the user left the screen while we waited

    if (isDone) {
      context.pop();
      return;
    }

    // Stay on the form, so nothing the user typed is lost
    setState(() => _isBusy = false);
    final error = ref.read(activitiesProvider).error;
    showAppMessage(
      context,
      error ?? 'Something went wrong. Try again.',
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.activity != null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SingleChildScrollView(
          child: Column(
            children: [
              ActivityPageHeader(
                title: isEditing ? 'Edit activity' : 'New activity',
                onBack: _isBusy ? null : () => context.pop(),
              ),
              // Keeps the button above the buttons or gesture line of the phone
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(key: _formKey, child: _buildFields(isEditing)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFields(bool isEditing) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        FormDropdown<ActivityType>(
          label: 'Activity',
          value: _type,
          items: {for (final type in ActivityType.values) type: type.label},
          onChanged: (type) => setState(() => _type = type),
        ),
        AppTextField(
          label: 'Duration in minutes',
          controller: _durationController,
          hint: 'For example, 30',
          keyboardType: TextInputType.number,
          validator: (value) =>
              checkDuration(int.tryParse((value ?? '').trim())),
        ),
        AppTextField(
          label: 'Distance in km (optional)',
          controller: _distanceController,
          hint: 'For example, 3.4',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: _checkDistanceText,
        ),
        OutlinedButton.icon(
          onPressed: _isBusy ? null : _pickDate,
          icon: const Icon(Icons.calendar_today_rounded),
          label: Text(formatDate(_date)),
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.primary,
            textStyle: textTheme.labelLarge,
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        AppButton(
          label: isEditing ? 'Save changes' : 'Add activity',
          isLoading: _isBusy,
          onPressed: _save,
        ),
        if (isEditing)
          TextButton(
            onPressed: _isBusy ? null : _delete,
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
              textStyle: textTheme.labelLarge,
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Delete activity'),
          ),
      ],
    );
  }
}
