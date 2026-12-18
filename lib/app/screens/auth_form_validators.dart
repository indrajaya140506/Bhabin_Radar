import '../../features/auth/models/registration_email.dart';

abstract final class AuthFormValidators {
  static String? requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = requiredText(value, 'Email');
    if (requiredError != null) {
      return requiredError;
    }

    final normalizedEmail = value!.trim();
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(normalizedEmail)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? registrationEmail(String? value) {
    return RegistrationEmail.validationError(value);
  }

  static String? phone(String? value) {
    final requiredError = requiredText(value, 'Nomor telepon');
    if (requiredError != null) {
      return requiredError;
    }

    final compact = value!.trim().replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(compact)) {
      return 'Format nomor telepon tidak valid';
    }
    return null;
  }

  static String? password(String? value) {
    return requiredText(value, 'Password');
  }

  static String? currentPassword(String? value) {
    return requiredText(value, 'Password lama');
  }

  static String? confirmPassword(String? value, String password) {
    final requiredError = requiredText(value, 'Konfirmasi password');
    if (requiredError != null) {
      return requiredError;
    }
    if (value != password) {
      return 'Konfirmasi password tidak sama';
    }
    return null;
  }

  static String? newPassword(String? value, String currentPassword) {
    final requiredError = requiredText(value, 'Password baru');
    if (requiredError != null) {
      return requiredError;
    }
    if (value!.length < 8) {
      return 'Password baru minimal 8 karakter';
    }
    if (value == currentPassword) {
      return 'Password baru harus berbeda dari password lama';
    }
    return null;
  }

  static String? confirmNewPassword(String? value, String newPassword) {
    final requiredError = requiredText(value, 'Konfirmasi password baru');
    if (requiredError != null) {
      return requiredError;
    }
    if (value != newPassword) {
      return 'Konfirmasi password baru tidak sama';
    }
    return null;
  }

  static String? confirmEmail(String? value, String email) {
    final emailError = AuthFormValidators.email(value);
    if (emailError != null) {
      return emailError;
    }
    if (value!.trim() != email.trim()) {
      return 'Konfirmasi email tidak sama';
    }
    return null;
  }
}
