import 'package:flutter_test/flutter_test.dart';

import 'package:bhabin_radar/app/screens/auth_form_validators.dart';

void main() {
  group('AuthFormValidators', () {
    test('validates required fields and email format', () {
      expect(AuthFormValidators.requiredText('  ', 'Nama'), 'Nama wajib diisi');
      expect(AuthFormValidators.email(''), 'Email wajib diisi');
      expect(
        AuthFormValidators.email('not-an-email'),
        'Format email tidak valid',
      );
      expect(AuthFormValidators.email('user@example.com'), isNull);
    });

    test('validates and normalizes registration email only', () {
      expect(
        AuthFormValidators.registrationEmail('indra@gmail.com'),
        'Username @gmail.com minimal 6 karakter.',
      );
      expect(
        AuthFormValidators.registrationEmail('test@gmail.com'),
        'Alamat email uji tidak dapat digunakan.',
      );
      expect(
        AuthFormValidators.registrationEmail('person@example.com'),
        'Domain email uji/cadangan tidak dapat digunakan.',
      );
      expect(
        AuthFormValidators.registrationEmail('person@service.test'),
        'Domain email uji/cadangan tidak dapat digunakan.',
      );
      expect(
        AuthFormValidators.registrationEmail('person@service.local'),
        'Domain email uji/cadangan tidak dapat digunakan.',
      );
      expect(
        AuthFormValidators.registrationEmail('person@service.invalid'),
        'Domain email uji/cadangan tidak dapat digunakan.',
      );
      expect(
        AuthFormValidators.registrationEmail(
          '  InDra01\u200B@gmail.com\uFEFF ',
        ),
        isNull,
      );
      expect(
        AuthFormValidators.registrationEmail('local..part@gmail.com'),
        'Format email tidak valid',
      );
      expect(AuthFormValidators.registrationEmail('indra01@gmail.com'), isNull);
      expect(
        AuthFormValidators.email('user@example.com'),
        isNull,
        reason: 'Existing login/email-change validation must remain unchanged.',
      );
    });

    test('requires matching registration password confirmation', () {
      expect(AuthFormValidators.password(''), 'Password wajib diisi');
      expect(
        AuthFormValidators.confirmPassword('different', 'password'),
        'Konfirmasi password tidak sama',
      );
      expect(
        AuthFormValidators.confirmPassword('password', 'password'),
        isNull,
      );
    });

    test('validates change-password requirements', () {
      expect(
        AuthFormValidators.newPassword('short', 'old-password'),
        'Password baru minimal 8 karakter',
      );
      expect(
        AuthFormValidators.newPassword('old-password', 'old-password'),
        'Password baru harus berbeda dari password lama',
      );
      expect(
        AuthFormValidators.confirmNewPassword(
          'different-password',
          'new-password',
        ),
        'Konfirmasi password baru tidak sama',
      );
      expect(
        AuthFormValidators.newPassword('new-password', 'old-password'),
        isNull,
      );
      expect(
        AuthFormValidators.confirmNewPassword('new-password', 'new-password'),
        isNull,
      );
    });
  });
}
