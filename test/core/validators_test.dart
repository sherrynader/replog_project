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

  test('a new password follows every rule', () {
    expect(checkPassword(''), 'Enter a password');
    expect(checkPassword('Ab1!'), 'Use at least 10 characters');
    expect(checkPassword('BLUE7RIVER!MOON'), 'Add a small letter');
    expect(checkPassword('blue7river!moon'), 'Add a capital letter');
    expect(checkPassword('BlueRiver!Moon'), 'Add a number');
    expect(checkPassword('Blue7RiverMoon'), 'Add a symbol, such as ! @ # ?');
    expect(checkPassword('Blue7River!Moon'), null);
    expect(checkPassword('Aa1!${'x7' * 40}'), 'Use at most 72 characters');
  });

  test('a new password cannot be easy to guess', () {
    for (final easy in ['Password123!', 'Qwerty!2026x', 'Aaaaaa!2468']) {
      expect(
        checkPassword(easy),
        'This password is too easy to guess',
        reason: easy,
      );
    }
    expect(
      checkPassword('Nourhan!2468', email: 'nourhan@mail.com'),
      'Do not use your email in the password',
    );
    expect(checkPassword('Nourhan!2468', email: 'sara@mail.com'), null);
  });

  test('the reset code has 6 to 10 numbers', () {
    expect(checkResetCode(''), 'Enter the code from the email');
    for (final wrong in ['12345', '12345678901', '12a456']) {
      expect(checkResetCode(wrong), isNotNull, reason: wrong);
    }
    for (final right in ['123456', ' 12345678 ']) {
      expect(checkResetCode(right), null, reason: right);
    }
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
