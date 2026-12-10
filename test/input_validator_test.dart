import 'package:exif_toolkit/authentication/input_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EmailValidator', () {
    test('accepts an ordinary address', () {
      expect(EmailValidator.validate('user@example.com'), isNull);
    });

    test('accepts an address with a subdomain', () {
      expect(EmailValidator.validate('user@mail.example.co.uk'), isNull);
    });

    test('accepts a top level domain that is longer than four letters', () {
      expect(EmailValidator.validate('user@example.museum'), isNull);
    });

    test('rejects an empty address', () {
      expect(EmailValidator.validate(''), isNotNull);
    });

    test('rejects an address without a domain', () {
      expect(EmailValidator.validate('user@'), isNotNull);
      expect(EmailValidator.validate('user@example'), isNotNull);
      expect(EmailValidator.validate('not-an-address'), isNotNull);
    });
  });

  group('PasswordValidator', () {
    test('accepts a password that satisfies every rule', () {
      expect(PasswordValidator.validate('Secret12!'), isNull);
    });

    test('rejects an empty password', () {
      expect(PasswordValidator.validate(''), isNotNull);
    });

    test('rejects a password that is too short', () {
      expect(PasswordValidator.validate('Se1!'), isNotNull);
    });

    test('rejects a password without a digit', () {
      expect(PasswordValidator.validate('Secret!'), isNotNull);
    });

    test('rejects a password without an uppercase letter', () {
      expect(PasswordValidator.validate('secret12!'), isNotNull);
    });

    test('rejects a password without a lowercase letter', () {
      expect(PasswordValidator.validate('SECRET12!'), isNotNull);
    });

    test('rejects a password without a special character', () {
      expect(PasswordValidator.validate('Secret12'), isNotNull);
    });
  });

  group('RetypePasswordValidator', () {
    test('accepts the same password', () {
      expect(RetypePasswordValidator.validate('Secret12', 'Secret12'), isNull);
    });

    test('rejects a different password', () {
      expect(RetypePasswordValidator.validate('Secret13', 'Secret12'), isNotNull);
    });

    test('rejects an empty confirmation', () {
      expect(RetypePasswordValidator.validate('', 'Secret12'), isNotNull);
    });
  });
}
