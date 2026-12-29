import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// A dropdown that looks like AppTextField: the label above a white box.
/// [items] maps each value to its text on screen.
class FormDropdown<T> extends StatelessWidget {
  const FormDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final T value;
  final Map<T, String> items;

  final ValueChanged<T> onChanged;

  /// Inside a Form, returns the error text, or null when the choice is fine.
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Screen readers skip the label, because the field reads it out
        ExcludeSemantics(child: Text(label, style: textTheme.bodyMedium)),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: DropdownButtonFormField<T>(
            initialValue: value,
            validator: validator,
            isExpanded: true,
            style: textTheme.bodyLarge,
            dropdownColor: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.all(16),
              enabledBorder: _border(Colors.transparent),
              focusedBorder: _border(AppColors.blue),
              errorBorder: _border(AppColors.error),
              focusedErrorBorder: _border(AppColors.error),
            ),
            items: [
              for (final item in items.entries)
                DropdownMenuItem(value: item.key, child: Text(item.value)),
            ],
            onChanged: (picked) {
              if (picked != null) onChanged(picked);
            },
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: color, width: 2),
    );
  }
}
