import 'package:flutter/material.dart';

import '../../models/exercise.dart';
import 'filter_pill.dart';

/// Six pills for choosing one muscle group inside a Form.
/// FormField lets the pills show an error, just like a text field.
class MuscleFormField extends StatelessWidget {
  const MuscleFormField({
    super.key,
    required this.initialValue,
    required this.onChanged,
  });

  final String? initialValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FormField<String>(
      initialValue: initialValue,
      validator: (muscle) => muscle == null ? 'Choose a muscle group.' : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text('Muscle group', style: textTheme.bodyMedium),
          // Wrap starts a new line when the pills do not fit.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final muscle in muscleGroups)
                FilterPill(
                  label: muscleGroupLabel(muscle),
                  isSelected: muscle == field.value,
                  onTap: () {
                    field.didChange(muscle); // for the validator
                    onChanged(muscle); // for the screen
                  },
                ),
            ],
          ),
          if (field.errorText != null)
            Text(
              field.errorText!,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
        ],
      ),
    );
  }
}
