import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/password_rules.dart';
import 'package:replog/core/validators.dart';

void main() {
  test('every suggested password is strong and different', () {
    final passwords = [for (var i = 0; i < 500; i++) generatePassword()];

    for (final password in passwords) {
      expect(password.length, 16);
      expect(checkPassword(password), null, reason: password);
      // Letters and numbers that look the same are left out
      expect(password.contains(RegExp('[O0Il1o]')), false, reason: password);
    }
    expect(passwords.toSet().length, passwords.length);
  });
}
