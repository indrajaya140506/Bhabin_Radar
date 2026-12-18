import 'package:flutter_test/flutter_test.dart';

import 'package:bhabin_radar/features/auth/data/auth_repository.dart';

void main() {
  group('AuthFailure.forRegistrationCode', () {
    test('maps known Supabase registration codes to safe Indonesian messages', () {
      expect(
        AuthFailure.forRegistrationCode('email_address_invalid').message,
        'Alamat email tidak valid atau ditolak sistem. Pastikan format benar, bukan domain uji, dan username Gmail minimal 6 karakter.',
      );
      expect(
        AuthFailure.forRegistrationCode('email_address_not_authorized').message,
        'Pengiriman email verifikasi dibatasi oleh SMTP bawaan Supabase (hanya untuk anggota tim proyek).',
      );
      expect(
        AuthFailure.forRegistrationCode('over_email_send_rate_limit').message,
        'Batas pengiriman email sementara tercapai. Silakan coba lagi nanti.',
      );
      expect(
        AuthFailure.forRegistrationCode('user_already_exists').message,
        'Email sudah terdaftar. Silakan login atau gunakan email lain.',
      );
      expect(
        AuthFailure.forRegistrationCode('email_exists').message,
        'Email sudah terdaftar. Silakan login atau gunakan email lain.',
      );
      expect(
        AuthFailure.forRegistrationCode('weak_password').message,
        'Password belum memenuhi ketentuan keamanan.',
      );
      expect(
        AuthFailure.forRegistrationCode('email_provider_disabled').message,
        'Pendaftaran menggunakan email sedang dinonaktifkan.',
      );
      expect(
        AuthFailure.forRegistrationCode(null).message,
        'Registrasi gagal. Periksa data dan coba kembali.',
      );
    });
  });

  test('maps email_not_confirmed during login to a helpful message', () {
    expect(
      AuthFailure.forLoginCode('email_not_confirmed').message,
      'Email akun ini belum terkonfirmasi di server Supabase. Untuk akun uji lama, konfirmasi akun lewat Supabase Dashboard/SQL Editor atau daftar akun baru setelah Confirm email dimatikan.',
    );
  });
}
