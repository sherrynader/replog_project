import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/validators.dart';

void main() {
  test('the name cannot be empty', () {
    expect(checkName('  '), 'Enter your name');
    expect(checkName('Sara Ahmed'), null);
  });

  test('the email must look like an email', () {
    expect(checkEmail(''), 'Enter your email');
    for (final wrong in [
      'sara',
      'sara@',
      '@mail.com',
      'sara@mail',
      'a b@c.d',
    ]) {
      expect(checkEmail(wrong), 'Enter a valid email', reason: wrong);
    }
    for (final right in ['sara@mail.com', ' s.a+1@mail.co.uk ']) {
      expect(checkEmail(right), null, reason: right);
    }
  });

  test('a new password has at least 8 characters', () {
    expect(checkPassword(''), 'Enter a password');
    expect(checkPassword('1234567'), 'Use at least 8 characters');
    expect(checkPassword('12345678'), null);
  });

  test('both passwords must match', () {
    expect(checkSamePassword('12345679', '12345678'), isNotNull);
    expect(checkSamePassword('12345678', '12345678'), null);
  });

  test('the height is empty or 100 to 250 cm', () {
    for (final right in ['', '100', '165', '250']) {
      expect(checkHeight(right), null, reason: right);
    }
    for (final wrong in ['99', '251', 'abc']) {
      expect(checkHeight(wrong), isNotNull, reason: wrong);
    }
  });
}
