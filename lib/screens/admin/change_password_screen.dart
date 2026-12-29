import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/validators.dart';
import '../../notifiers/auth_notifier.dart';
import '../../widgets/page_header.dart';
import '../../widgets/password_field.dart';
import '../../widgets/submit_button.dart';

/// Changes the password of the logged-in admin, after asking the old one.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _repeat = TextEditingController();
  bool _isBusy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });

    final error = await ref
        .read(authProvider.notifier)
        .changePassword(current: _current.text, newPassword: _new.text);
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _isBusy = false;
        _error = error;
      });
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Your password was changed.')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            PageHeader(
              color: AppColors.ink,
              laneColor: AppColors.inkLane,
              heading: 'Change password',
              child: Text(
                'Choose one that you do not use anywhere else.',
                style: textTheme.bodyLarge?.copyWith(color: AppColors.blueTint),
              ),
            ),
            Padding(padding: const EdgeInsets.all(20), child: _buildForm()),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      // A mistake disappears as soon as it is corrected
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          PasswordField(
            controller: _current,
            label: 'Current password',
            validator: (text) =>
                (text ?? '').isEmpty ? 'Enter your current password' : null,
          ),
          PasswordField(
            controller: _new,
            label: 'New password, 8 characters or more',
            isNew: true,
            validator: checkPassword,
          ),
          PasswordField(
            controller: _repeat,
            label: 'Repeat new password',
            isNew: true,
            validator: (text) => checkSamePassword(text, _new.text),
            onSubmitted: _save,
          ),
          const SizedBox(height: 12),
          SubmitButton(
            label: 'Change password',
            isBusy: _isBusy,
            error: _error,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
