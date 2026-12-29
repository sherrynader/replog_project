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

/// A new password needs at least 8 characters.
String? checkPassword(String? text) {
  final password = text ?? '';
  if (password.isEmpty) return 'Enter a password';
  if (password.length < 8) return 'Use at least 8 characters';
  return null;
}

/// The second password must be the same as the first [password].
String? checkSamePassword(String? text, String password) {
  if (text != password) return 'The passwords do not match';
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
