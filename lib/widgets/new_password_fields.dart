import 'package:flutter/material.dart';

import '../core/validators.dart';
import 'password_checklist.dart';
import 'password_field.dart';
import 'password_suggestion_sheet.dart';

/// Everything for choosing a new password: the two fields, the checklist and
/// a button that suggests a strong one. It goes inside a Form.
class NewPasswordFields extends StatelessWidget {
  const NewPasswordFields({
    super.key,
    required this.password,
    required this.repeat,
    required this.email,
    required this.onSubmitted,
    this.label = 'Password',
    this.repeatLabel = 'Repeat password',
  });

  final TextEditingController password;
  final TextEditingController repeat;

  /// Reads the user's email, because it cannot be part of the password.
  final ValueGetter<String> email;

  /// Runs when the user presses Done on the last field.
  final VoidCallback onSubmitted;
  final String label;
  final String repeatLabel;

  Future<void> _suggest(BuildContext context) async {
    final suggestion = await showPasswordSuggestion(context);
    if (suggestion == null || !context.mounted) return;
    password.text = suggestion;
    repeat.text = suggestion;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PasswordField(
          controller: password,
          label: label,
          isNew: true,
          validator: (text) => checkPassword(text, email: email()),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _suggest(context),
            icon: const Icon(Icons.auto_awesome_rounded),
            label: const Text('Suggest a strong password'),
          ),
        ),
        PasswordChecklist(controller: password),
        const SizedBox(height: 16),
        PasswordField(
          controller: repeat,
          label: repeatLabel,
          isNew: true,
          validator: (text) => checkSamePassword(text, password.text),
          onSubmitted: onSubmitted,
        ),
      ],
    );
  }
}
