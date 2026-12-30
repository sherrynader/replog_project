import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/validators.dart';
import '../../notifiers/auth_notifier.dart';
import '../../widgets/app_message.dart';
import '../../widgets/new_password_fields.dart';
import '../../widgets/page_header.dart';
import '../../widgets/submit_button.dart';

/// Resets a forgotten password in two steps: first the email, then the code
/// from that email with a new password.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.email = ''});

  /// The email that was already typed on Login.
  final String email;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _emailController = TextEditingController(text: widget.email);
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatController = TextEditingController();

  // Saved here, because ref cannot be used in dispose()
  late final AuthNotifier _auth = ref.read(authProvider.notifier);

  /// Where the code was sent, or null in the first step.
  String? _sentTo;
  bool _isBusy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _auth.cancelReset(); // starts clean, and fills _auth in time for dispose()
  }

  @override
  void dispose() {
    // Does nothing after a reset that was finished
    _auth.cancelReset();
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  /// Runs [action] with a spinner. Returns true when there was no error.
  Future<bool> _run(Future<String?> Function() action) async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    final error = await action();
    if (!mounted) return false;
    setState(() {
      _isBusy = false;
      _error = error;
    });
    return error == null;
  }

  Future<void> _sendCode() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    if (await _run(() => _auth.sendResetCode(email))) {
      setState(() => _sentTo = email);
    }
  }

  Future<void> _sendAgain() async {
    if (await _run(() => _auth.sendResetCode(_sentTo!)) && mounted) {
      showAppMessage(context, 'We sent a new code.');
    }
  }

  Future<void> _savePassword() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;
    final isSaved = await _run(
      () => _auth.resetPassword(
        email: _sentTo!,
        code: _codeController.text,
        newPassword: _passwordController.text,
      ),
    );
    if (!isSaved || !mounted) return;
    showAppMessage(context, 'Your password was changed.');
    context.go('/'); // closes this screen; AuthGate now shows the tabs
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final sentTo = _sentTo;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            PageHeader(
              color: AppColors.blue,
              laneColor: AppColors.blueLane,
              heading: 'Forgot password',
              child: Text(
                sentTo == null
                    ? 'We will email you a code to choose a new one.'
                    : 'If $sentTo has an account, the code is in its inbox. '
                          'Look in Spam too.',
                style: textTheme.bodyLarge?.copyWith(color: AppColors.blueTint),
              ),
            ),
            // Keeps the button above the buttons or gesture line of the phone
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  // A mistake disappears as soon as it is corrected
                  autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                  child: AutofillGroup(
                    child: sentTo == null
                        ? _buildEmailStep()
                        : _buildPasswordStep(sentTo),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailStep() {
    return Column(
      key: const ValueKey('email step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          validator: checkEmail,
          onFieldSubmitted: (text) => _sendCode(),
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        const SizedBox(height: 24),
        SubmitButton(
          label: 'Send code',
          isBusy: _isBusy,
          error: _error,
          onPressed: _sendCode,
        ),
      ],
    );
  }

  Widget _buildPasswordStep(String email) {
    return Column(
      key: const ValueKey('password step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _codeController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          validator: checkResetCode,
          decoration: const InputDecoration(labelText: 'Code from the email'),
        ),
        const SizedBox(height: 12),
        NewPasswordFields(
          password: _passwordController,
          repeat: _repeatController,
          label: 'New password',
          repeatLabel: 'Repeat new password',
          email: () => email,
          onSubmitted: _savePassword,
        ),
        const SizedBox(height: 24),
        SubmitButton(
          label: 'Save new password',
          isBusy: _isBusy,
          error: _error,
          onPressed: _savePassword,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _isBusy ? null : _sendAgain,
          child: const Text('Send the code again'),
        ),
      ],
    );
  }
}
