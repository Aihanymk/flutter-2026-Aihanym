import 'package:flutter_test/flutter_test.dart';
import 'package:warmup3_form/validators.dart';

void main() {
  group('validateName', () {
    test('empty', () => expect(validateName(''), 'Enter your name'));
    test('spaces only', () => expect(validateName('   '), 'Enter your name'));
    test('too short', () => expect(validateName('A'), 'Name is too short'));
    test('valid', () => expect(validateName('Aihanym'), isNull));
  });

  group('validateEmail', () {
    test('empty', () => expect(validateEmail(''), 'Enter your email'));
    test('no at', () => expect(validateEmail('aihanym.kz'), 'Enter a valid email'));
    test('no domain dot', () => expect(validateEmail('a@kz'), 'Enter a valid email'));
    test('valid', () => expect(validateEmail('aihanymk03@gmail.com'), isNull));
  });
}
