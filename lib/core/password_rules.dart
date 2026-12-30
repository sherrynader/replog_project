import 'dart:math';

/// One thing a new password needs, with the text users see in the checklist.
class PasswordRule {
  const PasswordRule(this.label, this.message, this.isMet);

  final String label;

  /// Shown under the field when this rule is not met.
  final String message;
  final bool Function(String password) isMet;
}

const int minPasswordLength = 10;

/// Supabase does not accept a longer password.
const int maxPasswordLength = 72;

const String _symbols = r'!@#$%&*?-_+=';

/// Everything a new password needs. The checklist shows them in this order.
final List<PasswordRule> passwordRules = [
  PasswordRule(
    '$minPasswordLength characters or more',
    'Use at least $minPasswordLength characters',
    (password) => password.length >= minPasswordLength,
  ),
  PasswordRule(
    'A small letter (a-z)',
    'Add a small letter',
    (password) => password.contains(RegExp('[a-z]')),
  ),
  PasswordRule(
    'A capital letter (A-Z)',
    'Add a capital letter',
    (password) => password.contains(RegExp('[A-Z]')),
  ),
  PasswordRule(
    'A number (0-9)',
    'Add a number',
    (password) => password.contains(RegExp('[0-9]')),
  ),
  PasswordRule(
    'A symbol, such as ! @ # ?',
    'Add a symbol, such as ! @ # ?',
    // The symbols on a normal keyboard, which are the ones Supabase counts
    (password) => password.contains(RegExp(r'[!-/:-@\[-`{-~]')),
  ),
];

/// Words that people try first when they guess a password.
const List<String> _easyWords = [
  'password',
  'passw0rd',
  'p@ssword',
  'p@ssw0rd',
  'qwerty',
  'asdfgh',
  '123456',
  '654321',
  'abcdef',
  'abc123',
  'iloveyou',
  'welcome',
  'admin',
  'letmein',
  'replog',
];

/// True when [password] has an easy word in it, or one character many times.
bool isEasyToGuess(String password) {
  final small = password.toLowerCase();
  if (_easyWords.any(small.contains)) return true;
  return RegExp(r'(.)\1{3}').hasMatch(small); // such as aaaa or 1111
}

/// True when [password] has the first part of [email] in it.
bool hasEmailName(String password, String email) {
  final name = email.trim().toLowerCase().split('@').first;
  // A very short name is in many good passwords by accident
  return name.length >= 4 && password.toLowerCase().contains(name);
}

/// Makes a strong password that nobody can guess.
/// Letters and numbers that look the same, such as O and 0, are left out.
String generatePassword({int length = 16, Random? random}) {
  // Random.secure() cannot be predicted, unlike a normal Random()
  final dice = random ?? Random.secure();
  const groups = [
    'abcdefghijkmnpqrstuvwxyz',
    'ABCDEFGHJKLMNPQRSTUVWXYZ',
    '23456789',
    _symbols,
  ];
  final all = groups.join();
  String pick(String from) => from[dice.nextInt(from.length)];

  while (true) {
    final characters = [
      for (final group in groups) pick(group), // one of each kind
      for (var i = groups.length; i < length; i++) pick(all),
    ]..shuffle(dice);
    final password = characters.join();
    if (!isEasyToGuess(password)) return password;
  }
}
