import 'package:flutter/material.dart';

/// Asks before a weight is deleted. Returns true or false when closed.
/// Temporary: use Member 2's confirm_dialog.dart once it exists.
class DeleteWeightDialog extends StatelessWidget {
  const DeleteWeightDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete weight?'),
      content: const Text('You cannot undo this.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
