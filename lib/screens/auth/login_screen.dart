import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/validators.dart';
import '../../notifiers/auth_notifier.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/password_field.dart';
import '../../widgets/submit_button.dart';
import '../../widgets/top_header.dart';

/// Email and password. After a log in, AuthGate opens the five tabs.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isBusy = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });

    final error = await ref
        .read(authProvider.notifier)
        .logIn(
          email: _emailController.text,
          password: _passwordController.text,
        );

    // After a log in, AuthGate has already replaced this screen
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(Theme.of(context).textTheme),
            Padding(padding: const EdgeInsets.all(20), child: _buildForm()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(TextTheme textTheme) {
    return TopHeader(
      color: AppColors.blue,
      laneColor: AppColors.blueLane,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppLogo(),
          const SizedBox(height: 64),
          Text(
            'Welcome back',
            style: textTheme.displaySmall?.copyWith(color: AppColors.surface),
          ),
          const SizedBox(height: 8),
          Text(
            'Log in to keep moving.',
            style: textTheme.bodyLarge?.copyWith(color: AppColors.blueTint),
          ),
        ],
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
              label: 'Password',
              // Only a new password has to follow the rules
              validator: (text) =>
                  (text ?? '').isEmpty ? 'Enter your password' : null,
              onSubmitted: _logIn,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _isBusy
                    ? null
                    : () => context.push(
                        '/forgot-password',
                        extra: _emailController.text.trim(),
                      ),
                child: const Text('Forgot password?'),
              ),
            ),
            const SizedBox(height: 12),
            SubmitButton(
              label: 'Log in',
              isBusy: _isBusy,
              error: _error,
              onPressed: _logIn,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _isBusy ? null : () => context.push('/register'),
              child: const Text('New here? Create an account'),
            ),
          ],
        ),
      ),
    );
  }
}
