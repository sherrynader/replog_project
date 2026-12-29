import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/goal.dart';
import '../../notifiers/goals_notifier.dart';
import '../../notifiers/weight_notifier.dart';
import '../../widgets/activity_page_header.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_message.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/number_input.dart';
import '../../widgets/number_wheel_picker.dart';

/// The numbers the wheel offers for each goal, and the one it starts with.
const _ranges = {
  GoalType.weeklyWorkouts: NumberRange(min: 1, max: 14, step: 1, initial: 3),
  GoalType.weeklyActiveMinutes: NumberRange(
    min: 10,
    max: 1500,
    step: 10,
    initial: 150,
  ),
  GoalType.dailyWater: NumberRange(
    min: 250,
    max: 6000,
    step: 250,
    initial: 2000,
  ),
  GoalType.targetWeight: NumberRange(min: 30, max: 300, step: 0.5, initial: 70),
};

/// Sets the target of one [type] of goal, or changes [goal] when it is saved.
class GoalFormScreen extends ConsumerStatefulWidget {
  const GoalFormScreen({super.key, required this.type, this.goal});

  final GoalType type;
  final Goal? goal;

  @override
  ConsumerState<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends ConsumerState<GoalFormScreen> {
  late double _target = widget.goal?.target ?? _firstTarget;
  bool _isBusy = false; // ignores a second tap while saving

  /// A target weight starts at the weight of today, so it is a short scroll.
  double get _firstTarget {
    final weights = ref.read(weightLogsProvider).items;
    if (widget.type == GoalType.targetWeight && weights.isNotEmpty) {
      return weights.first.weightKg;
    }
    return _ranges[widget.type]!.initial;
  }

  Future<void> _save() async {
    // A goal of this type can be saved already, when the page was opened
    // before the goals were loaded
    var existing = widget.goal;
    for (final goal in ref.read(goalsProvider).items) {
      if (goal.type == widget.type) existing = goal;
    }
    final goal = Goal(
      id: existing?.id,
      userId: existing?.userId,
      type: widget.type,
      target: _target,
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
    showAppMessage(
      context,
      error ?? 'Something went wrong. Try again.',
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SingleChildScrollView(
          child: Column(
            children: [
              ActivityPageHeader(
                title: widget.goal == null ? 'Set a goal' : 'Edit goal',
                onBack: _isBusy ? null : () => context.pop(),
              ),
              // Keeps the button above the buttons or gesture line of the phone
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: _buildFields(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFields(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final type = widget.type;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(type.label, style: textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                type.detail,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              // The unit always belongs to the goal, such as ml for water
              NumberInput(
                title: type.label,
                label: type.unit,
                range: _ranges[type]!,
                value: _target,
                onChanged: (number) => setState(() => _target = number),
              ),
            ],
          ),
        ),
        AppButton(label: 'Save goal', isLoading: _isBusy, onPressed: _save),
        if (widget.goal != null)
          TextButton(
            onPressed: _isBusy ? null : _delete,
            style: TextButton.styleFrom(
              foregroundColor: colors.error,
              textStyle: textTheme.labelLarge,
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Delete goal'),
          ),
      ],
    );
  }
}
