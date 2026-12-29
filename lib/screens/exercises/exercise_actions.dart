import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/exercise.dart';
import '../../notifiers/exercises_notifier.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_message.dart';
import '../../widgets/confirm_dialog.dart';

/// The Edit and Delete buttons under the user's own exercise.
class ExerciseActions extends ConsumerStatefulWidget {
  const ExerciseActions({super.key, required this.exercise});

  final Exercise exercise;

  @override
  ConsumerState<ExerciseActions> createState() => _ExerciseActionsState();
}

class _ExerciseActionsState extends ConsumerState<ExerciseActions> {
  bool _isDeleting = false;

  Future<void> _delete() async {
    final isSure = await showConfirmDialog(
      context,
      title: 'Delete this exercise?',
      message: '${widget.exercise.name} will be removed from your library.',
      confirmLabel: 'Delete',
    );
    if (!isSure || !mounted) return;

    setState(() => _isDeleting = true);

    final isDeleted = await ref
        .read(exercisesProvider.notifier)
        .deleteItem(widget.exercise.id!);

    if (!mounted) return; // the user left the screen while we waited
    if (isDeleted) {
      context.pop();
      return;
    }

    setState(() => _isDeleting = false);
    showAppMessage(
      context,
      'Could not delete the exercise. Try again.',
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      children: [
        AppButton(
          label: 'Edit exercise',
          onPressed: _isDeleting
              ? null
              : () => context.push('/exercises/form', extra: widget.exercise),
        ),
        AppButton(
          label: 'Delete exercise',
          isSecondary: true,
          isLoading: _isDeleting,
          onPressed: _delete,
        ),
      ],
    );
  }
}
