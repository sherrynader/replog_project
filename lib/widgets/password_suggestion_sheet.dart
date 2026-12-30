import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/password_rules.dart';
import 'app_button.dart';

/// Shows a strong password that the app made.
/// Returns it when the user wants it, or null when the sheet is closed.
Future<String?> showPasswordSuggestion(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.surface,
    showDragHandle: true,
    isScrollControlled: true, // as tall as large text needs
    builder: (context) => const _PasswordSuggestion(),
  );
}

class _PasswordSuggestion extends StatefulWidget {
  const _PasswordSuggestion();

  @override
  State<_PasswordSuggestion> createState() => _PasswordSuggestionState();
}

class _PasswordSuggestionState extends State<_PasswordSuggestion> {
  String _password = generatePassword();
  bool _isCopied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _password));
    if (mounted) setState(() => _isCopied = true);
  }

  void _makeAnother() {
    setState(() {
      _password = generatePassword();
      _isCopied = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('A strong password for you', style: textTheme.titleLarge),
            const SizedBox(height: 16),
            // FittedBox keeps it on one line on a small phone
            FittedBox(
              fit: BoxFit.scaleDown,
              child: SelectableText(
                _password,
                maxLines: 1,
                style: textTheme.titleLarge?.copyWith(
                  fontFamily: 'monospace',
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Copy it and keep it somewhere safe. The app cannot show it '
              'to you again.',
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: _copy,
                  icon: Icon(
                    _isCopied ? Icons.check_rounded : Icons.copy_rounded,
                  ),
                  label: Text(_isCopied ? 'Copied' : 'Copy'),
                ),
                TextButton.icon(
                  onPressed: _makeAnother,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Another one'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Use this password',
              onPressed: () => Navigator.pop(context, _password),
            ),
          ],
        ),
      ),
    );
  }
}
