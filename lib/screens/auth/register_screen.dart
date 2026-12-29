import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/validators.dart';
import '../../notifiers/auth_notifier.dart';
import '../../widgets/page_header.dart';
import '../../widgets/password_field.dart';
import '../../widgets/submit_button.dart';

/// Creates an account and logs the new user in.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatController = TextEditingController();
  bool _isBusy = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });

    final error = await ref
        .read(authProvider.notifier)
        .signUp(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
    if (!mounted) return;

    if (error == null) {
      context.go('/'); // closes this screen; AuthGate now shows the tabs
      return;
    }
    setState(() {
      _isBusy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            PageHeader(
              color: AppColors.blue,
              laneColor: AppColors.blueLane,
              heading: 'Create account',
              child: Text(
                'It takes less than a minute.',
                style: textTheme.bodyLarge?.copyWith(color: AppColors.blueTint),
              ),
            ),
            // Keeps the button above the buttons or gesture line of the phone
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _buildForm(),
              ),
            ),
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
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: checkName,
              decoration: const InputDecoration(labelText: 'Full name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: checkEmail,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            PasswordField(
              controller: _passwordController,
              label: 'Password, 8 characters or more',
              isNew: true,
              validator: checkPassword,
            ),
            const SizedBox(height: 12),
            PasswordField(
              controller: _repeatController,
              label: 'Repeat password',
              isNew: true,
              validator: (text) =>
                  checkSamePassword(text, _passwordController.text),
              onSubmitted: _register,
            ),
            const SizedBox(height: 24),
            SubmitButton(
              label: 'Create account',
              isBusy: _isBusy,
              error: _error,
              onPressed: _register,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _isBusy ? null : () => context.go('/'),
              child: const Text('Already have an account? Log in'),
            ),
          ],
        ),
      ),
    );
  }
}
