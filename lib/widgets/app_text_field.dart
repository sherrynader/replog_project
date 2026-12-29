import 'package:flutter/material.dart';

/// A white text field with its label above and its error message below.
/// Inside a Form, [validator] returns the error text, or null when it is fine.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;

  /// Hides the text, for passwords. Only works with one line.
  final bool obscureText;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The label. Screen readers skip it, because the field reads it out.
        ExcludeSemantics(child: Text(label, style: textTheme.bodyMedium)),
        const SizedBox(height: 8),
        // The field. Flutter shows the error text under it.
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            obscureText: obscureText,
            maxLines: maxLines,
            style: textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              errorStyle: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
              errorMaxLines: 2,
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              contentPadding: const EdgeInsets.all(16),
              // A line appears only when typing or when there is an error.
              enabledBorder: _border(Colors.transparent),
              focusedBorder: _border(Theme.of(context).colorScheme.primary),
              errorBorder: _border(Theme.of(context).colorScheme.error),
              focusedErrorBorder: _border(Theme.of(context).colorScheme.error),
            ),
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
