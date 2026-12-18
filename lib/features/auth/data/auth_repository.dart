import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/registration_email.dart';
import '../models/profile.dart';

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  factory AuthFailure.forRegistrationCode(String? code) {
    return AuthFailure(switch (code) {
      'email_address_invalid' =>
        'Alamat email tidak valid atau ditolak sistem. Pastikan format benar, bukan domain uji, dan username Gmail minimal 6 karakter.',
      'email_address_not_authorized' =>
        'Pengiriman email verifikasi dibatasi oleh SMTP bawaan Supabase (hanya untuk anggota tim proyek).',
      'over_email_send_rate_limit' =>
        'Batas pengiriman email sementara tercapai. Silakan coba lagi nanti.',
      'user_already_exists' || 'email_exists' =>
        'Email sudah terdaftar. Silakan login atau gunakan email lain.',
      'weak_password' => 'Password belum memenuhi ketentuan keamanan.',
      'email_provider_disabled' =>
        'Pendaftaran menggunakan email sedang dinonaktifkan.',
      _ => 'Registrasi gagal. Periksa data dan coba kembali.',
    });
  }

  factory AuthFailure.forLoginCode(String? code) {
    return AuthFailure(switch (code) {
      'email_not_confirmed' =>
        'Email akun ini belum terkonfirmasi di server Supabase. Untuk akun uji lama, konfirmasi akun lewat Supabase Dashboard/SQL Editor atau daftar akun baru setelah Confirm email dimatikan.',
      _ => 'Login gagal. Periksa email dan password.',
    });
  }

  @override
  String toString() => message;
}

class PendingEmailVerification {
  const PendingEmailVerification(this.email);

  final String email;
}

class RegistrationResult {
  const RegistrationResult._({required this.email, this.profile});

  const RegistrationResult.confirmationRequired(String email)
    : this._(email: email);

  factory RegistrationResult.authenticated(Profile profile) {
    return RegistrationResult._(email: profile.email, profile: profile);
  }

  final String email;
  final Profile? profile;
}

abstract interface class AuthRepository {
  Future<Profile?> restoreProfile();

  Future<Profile> signIn({required String email, required String password});

  Future<RegistrationResult> registerUser({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });

  Future<void> resendSignupVerification(String email);

  Future<void> changeEmail(String newEmail);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Profile?> restoreProfile() {
    return _execute(() async {
      final user = _client.auth.currentUser;
      if (user == null) {
        return null;
      }
      if (user.emailConfirmedAt == null) {
        await _client.auth.signOut();
        throw const AuthFailure(
          'Email belum diverifikasi. Verifikasi email sebelum login.',
        );
      }
      return _loadProfile(user.id, user.email ?? '');
    });
  }

  @override
  Future<Profile> signIn({required String email, required String password}) {
    return _execute(() async {
      final AuthResponse response;
      try {
        response = await _client.auth.signInWithPassword(
          email: email.trim(),
          password: password,
        );
      } on AuthException catch (error) {
        if (error.code == 'email_not_confirmed') {
          throw AuthFailure.forLoginCode(error.code);
        }
        rethrow;
      }
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Login gagal. Periksa email dan password.');
      }
      return _loadProfile(user.id, user.email ?? email.trim());
    });
  }

  @override
  Future<RegistrationResult> registerUser({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    return _execute(() async {
      final normalizedEmail = RegistrationEmail.normalize(email);
      final validationError = RegistrationEmail.validationError(
        normalizedEmail,
      );
      if (validationError != null) {
        throw AuthFailure(validationError);
      }

      final AuthResponse response;
      try {
        response = await _client.auth.signUp(
          email: normalizedEmail,
          password: password,
          data: {'full_name': fullName.trim(), 'phone': phone.trim()},
        );
      } on AuthException catch (error) {
        if (kDebugMode) {
          debugPrint(
            '[AuthRegister] code=${error.code}, statusCode=${error.statusCode}',
          );
        }
        throw AuthFailure.forRegistrationCode(error.code);
      }

      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Registrasi gagal. Coba kembali.');
      }
      if (response.session == null) {
        return RegistrationResult.confirmationRequired(normalizedEmail);
      }
      final profile = await _loadProfile(
        user.id,
        user.email ?? normalizedEmail,
      );
      return RegistrationResult.authenticated(profile);
    });
  }

  @override
  Future<void> resendSignupVerification(String email) {
    return _execute(() async {
      await _client.auth.resend(type: OtpType.signup, email: email.trim());
    });
  }

  @override
  Future<void> changeEmail(String newEmail) {
    return _execute(() async {
      await _client.auth.updateUser(UserAttributes(email: newEmail.trim()));
    });
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _execute(() async {
      final user = _client.auth.currentUser;
      final email = user?.email;
      if (user == null || email == null || email.isEmpty) {
        throw const AuthFailure(
          'Sesi tidak valid. Login kembali sebelum mengubah password.',
        );
      }

      try {
        final response = await _client.auth.signInWithPassword(
          email: email,
          password: currentPassword,
        );
        if (response.user?.emailConfirmedAt == null) {
          throw const AuthFailure(
            'Email harus diverifikasi sebelum password dapat diubah.',
          );
        }
      } on AuthException catch (error) {
        if (_isInvalidCredentials(error.message)) {
          throw const AuthFailure('Password lama salah.');
        }
        rethrow;
      }

      await _client.auth.updateUser(UserAttributes(password: newPassword));
    });
  }

  @override
  Future<void> signOut() {
    return _execute(() => _client.auth.signOut());
  }

  Future<Profile> _loadProfile(String userId, String email) async {
    final row = await _client
        .from('profiles')
        .select('id, full_name, phone, role, photo_url, region_id')
        .eq('id', userId)
        .maybeSingle();
    if (row == null) {
      throw const AuthFailure(
        'Profil akun tidak ditemukan. Hubungi pengelola sistem.',
      );
    }
    try {
      return Profile.fromJson(Map<String, dynamic>.from(row), authEmail: email);
    } on FormatException {
      throw const AuthFailure(
        'Data profil akun tidak valid. Hubungi pengelola sistem.',
      );
    }
  }

  Future<T> _execute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on AuthFailure {
      rethrow;
    } on AuthException catch (error) {
      throw AuthFailure(_authErrorMessage(error.message));
    } on PostgrestException {
      throw const AuthFailure(
        'Profil tidak dapat dimuat. Periksa koneksi dan coba kembali.',
      );
    }
  }

  String _authErrorMessage(String message) {
    final normalized = message.toLowerCase();
    if (_isInvalidCredentials(normalized)) {
      return 'Email atau password tidak cocok.';
    }
    if (normalized.contains('already registered') ||
        normalized.contains('already been registered') ||
        normalized.contains('user already exists')) {
      return 'Email sudah digunakan.';
    }
    if (normalized.contains('email not confirmed')) {
      return 'Email belum diverifikasi. Periksa email atau kirim ulang verifikasi.';
    }
    if (normalized.contains('expired') ||
        normalized.contains('invalid token') ||
        normalized.contains('token has expired')) {
      return 'Tautan verifikasi tidak valid atau sudah kedaluwarsa. Kirim ulang email verifikasi.';
    }
    if (normalized.contains('network') ||
        normalized.contains('socket') ||
        normalized.contains('fetch')) {
      return 'Tidak dapat terhubung ke layanan. Periksa koneksi internet.';
    }
    return 'Permintaan autentikasi gagal. Periksa data dan coba kembali.';
  }

  bool _isInvalidCredentials(String message) {
    final normalized = message.toLowerCase();
    return normalized.contains('invalid login credentials') ||
        normalized.contains('invalid credentials');
  }
}
