import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/progress_stats.dart';
import '../../models/goal.dart';
import '../../notifiers/goals_notifier.dart';
import '../../widgets/activity_page_header.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/form_dropdown.dart';

/// Adds a new goal, or edits [goal] when one is given.
class GoalFormScreen extends ConsumerStatefulWidget {
  const GoalFormScreen({super.key, this.goal});

  final Goal? goal;

  @override
  ConsumerState<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends ConsumerState<GoalFormScreen> {
  // The key lets _save() ask the Form to check the field.
  final _formKey = GlobalKey<FormState>();
  final _targetController = TextEditingController();

  /// The type picked in the dropdown, or null until one is picked or saved.
  GoalType? _picked;
  bool _isBusy = false; // ignores a second tap while saving

  @override
  void initState() {
    super.initState();

    final existing = widget.goal;
    if (existing != null) _targetController.text = formatKg(existing.target);
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _save(GoalType type) async {
    // Shows the error message and stops when something is wrong.
    if (!_formKey.currentState!.validate()) return;
    _picked = type;

    final existing = widget.goal;
    final goal = Goal(
      id: existing?.id,
      userId: existing?.userId,
      type: type,
      target: double.parse(_targetController.text.trim()),
    );

    final notifier = ref.read(goalsProvider.notifier);
    await _run(
      () => existing == null ? notifier.addItem(goal) : notifier.editItem(goal),
    );
  }

  Future<void> _delete() async {
    final isConfirmed = await showConfirmDialog(
      context,
      title: 'Delete goal?',
      message: 'Your workouts, activities, water and weights stay.',
      confirmLabel: 'Delete',
    );
    if (!isConfirmed || !mounted) return;

    await _run(
      () => ref.read(goalsProvider.notifier).deleteItem(widget.goal!.id!),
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
    final error = ref.read(goalsProvider).error;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(error ?? 'Something went wrong. Try again.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.goal;
    final goals = ref.watch(goalsProvider).items;

    // A new goal can only have a type the user does not have yet. The picked
    // one stays in the list, because it is taken as soon as it is saved.
    final freeTypes = [
      for (final type in GoalType.values)
        if (type == _picked || !goals.any((goal) => goal.type == type)) type,
    ];
    final type = existing?.type ?? _picked ?? freeTypes.firstOrNull;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SingleChildScrollView(
          child: Column(
            children: [
              ActivityPageHeader(
                title: existing == null ? 'New goal' : 'Edit goal',
                onBack: _isBusy ? null : () => context.pop(),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: type == null
                    ? const Text('You have set every goal. Edit one instead.')
                    : Form(key: _formKey, child: _buildFields(type, freeTypes)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFields(GoalType type, List<GoalType> freeTypes) {
    final textTheme = Theme.of(context).textTheme;
    final isEditing = widget.goal != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        // The type of a saved goal stays the same
        if (isEditing)
          Text(type.label, style: textTheme.titleLarge)
        else
          FormDropdown<GoalType>(
            label: 'Goal',
            value: type,
            items: {for (final free in freeTypes) free: free.label},
            onChanged: (picked) => setState(() => _picked = picked),
          ),
        AppTextField(
          label: 'Target in ${type.unit}',
          controller: _targetController,
          keyboardType: TextInputType.numberWithOptions(
            decimal: type == GoalType.targetWeight,
          ),
          validator: (value) {
            return checkTarget(type, double.tryParse((value ?? '').trim()));
          },
        ),
        AppButton(
          label: isEditing ? 'Save changes' : 'Add goal',
          isLoading: _isBusy,
          onPressed: () => _save(type),
        ),
        if (isEditing)
          TextButton(
            onPressed: _isBusy ? null : _delete,
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
              textStyle: textTheme.labelLarge,
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Delete goal'),
          ),
      ],
    );
  }
}
