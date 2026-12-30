import 'password_rules.dart';

// Checks for the text fields. Each one returns the message to show, or null
// when the text is fine, which is what TextFormField expects.

/// The name cannot be empty.
String? checkName(String? text) {
  if ((text ?? '').trim().isEmpty) return 'Enter your name';
  return null;
}

/// The email needs text, an @, more text, a dot and an ending.
String? checkEmail(String? text) {
  final email = (text ?? '').trim();
  if (email.isEmpty) return 'Enter your email';

  final pattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  if (!pattern.hasMatch(email)) return 'Enter a valid email';
  return null;
}

/// A new password must follow every rule in password_rules.dart, and must not
/// be easy to guess. Log in does not use this, so old passwords still work.
String? checkPassword(String? text, {String email = ''}) {
  final password = text ?? '';
  if (password.isEmpty) return 'Enter a password';
  if (password.length > maxPasswordLength) {
    return 'Use at most $maxPasswordLength characters';
  }
  for (final rule in passwordRules) {
    if (!rule.isMet(password)) return rule.message;
  }
  if (isEasyToGuess(password)) return 'This password is too easy to guess';
  if (hasEmailName(password, email)) {
    return 'Do not use your email in the password';
  }
  return null;
}

/// The second password must be the same as the first [password].
String? checkSamePassword(String? text, String password) {
  if (text != password) return 'The passwords do not match';
  return null;
}

/// The code from the reset email. It has 6 to 10 numbers, set in Supabase.
String? checkResetCode(String? text) {
  final code = (text ?? '').trim();
  if (code.isEmpty) return 'Enter the code from the email';
  if (!RegExp(r'^[0-9]{6,10}$').hasMatch(code)) {
    return 'The code has at least 6 numbers';
  }
  return null;
}

/// The height is optional. When it is filled in, it is 100 to 250 cm.
String? checkHeight(String? text) {
  final typed = (text ?? '').trim();
  if (typed.isEmpty) return null;

  final height = int.tryParse(typed);
  if (height == null || height < 100 || height > 250) {
    return 'Height must be from 100 to 250 cm';
  }
  return null;
}
