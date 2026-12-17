import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/models/profile.dart';

class ProfileFailure implements Exception {
  const ProfileFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class ProfileRepository {
  Future<Profile> fetchOwnProfile();

  Future<Profile> updateOwnProfile({
    required String fullName,
    required String phone,
    String? photoUrl,
  });

  Future<void> requestEmailChange(String newEmail);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<String?> createSignedPhotoUrl(String photoPath);

  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String fileExtension,
  });
}

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  static const String _privateBucket = 'bhabin-private-media';
  static const int _signedUrlExpirySeconds = 300;
  static const int _maxPhotoBytes = 5 * 1024 * 1024;
  static const Set<String> _allowedExtensions = {'jpg', 'jpeg', 'png'};

  @override
  Future<Profile> fetchOwnProfile() {
    return _execute(() async {
      final user = _requireCurrentUser();
      final data = await _client
          .from('profiles')
          .select('id, full_name, phone, role, photo_url, region_id')
          .eq('id', user.id)
          .single();

      return Profile.fromJson(data, authEmail: user.email ?? '');
    });
  }

  @override
  Future<Profile> updateOwnProfile({
    required String fullName,
    required String phone,
    String? photoUrl,
  }) {
    return _execute(() async {
      final user = _requireCurrentUser();
      final payload = <String, dynamic>{
        'full_name': fullName.trim(),
        'phone': phone.trim(),
        if (photoUrl != null) 'photo_url': photoUrl.trim(),
      };

      final data = await _client
          .from('profiles')
          .update(payload)
          .eq('id', user.id)
          .select('id, full_name, phone, role, photo_url, region_id')
          .single();

      return Profile.fromJson(data, authEmail: user.email ?? '');
    });
  }

  @override
  Future<void> requestEmailChange(String newEmail) {
    return _execute(() async {
      _requireCurrentUser();
      await _client.auth.updateUser(UserAttributes(email: newEmail.trim()));
    });
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _execute(() async {
      final user = _requireCurrentUser();
      final email = user.email;
      if (email == null || email.isEmpty) {
        throw const ProfileFailure(
          'Sesi tidak valid. Login kembali sebelum mengubah password.',
        );
      }

      try {
        final response = await _client.auth.signInWithPassword(
          email: email,
          password: currentPassword,
        );
        if (response.user?.emailConfirmedAt == null) {
          throw const ProfileFailure(
            'Email harus diverifikasi sebelum password dapat diubah.',
          );
        }
      } on AuthException {
        throw const ProfileFailure('Password lama tidak sesuai.');
      }

      await _client.auth.updateUser(UserAttributes(password: newPassword));
    });
  }

  @override
  Future<String?> createSignedPhotoUrl(String photoPath) {
    return _execute(() async {
      _requireCurrentUser();
      final trimmed = photoPath.trim();
      if (trimmed.isEmpty) {
        return null;
      }
      return _client.storage
          .from(_privateBucket)
          .createSignedUrl(trimmed, _signedUrlExpirySeconds);
    });
  }

  @override
  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String fileExtension,
  }) {
    return _execute(() async {
      final user = _requireCurrentUser();
      final normalizedExt = fileExtension.trim().toLowerCase().replaceFirst(
        '.',
        '',
      );
      if (!_allowedExtensions.contains(normalizedExt)) {
        throw const ProfileFailure('Format foto harus JPG, JPEG, atau PNG.');
      }
      if (bytes.isEmpty || bytes.length > _maxPhotoBytes) {
        throw const ProfileFailure('Ukuran foto maksimal 5 MB.');
      }

      final storagePath = 'profiles/${user.id}/avatar.$normalizedExt';
      await _client.storage
          .from(_privateBucket)
          .uploadBinary(
            storagePath,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: normalizedExt == 'png' ? 'image/png' : 'image/jpeg',
            ),
          );
      return storagePath;
    });
  }

  User _requireCurrentUser() {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const ProfileFailure('Sesi tidak aktif. Silakan login kembali.');
    }
    return user;
  }

  Future<T> _execute<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ProfileFailure {
      rethrow;
    } on AuthException catch (error) {
      throw ProfileFailure(_mapAuthError(error));
    } on StorageException catch (error) {
      throw ProfileFailure(
        error.message.isNotEmpty
            ? 'Gagal mengakses media profil: ${error.message}'
            : 'Gagal mengakses media profil.',
      );
    } on PostgrestException catch (error) {
      throw ProfileFailure(
        error.message.isNotEmpty
            ? error.message
            : 'Gagal memproses data profil.',
      );
    } on FormatException catch (error) {
      throw ProfileFailure(error.message);
    } catch (_) {
      throw const ProfileFailure(
        'Terjadi kesalahan saat memproses profil. Coba kembali.',
      );
    }
  }

  String _mapAuthError(AuthException error) {
    final normalized = error.message.toLowerCase();
    if (normalized.contains('invalid login credentials')) {
      return 'Password lama tidak sesuai.';
    }
    if (normalized.contains('already registered') ||
        normalized.contains('already been registered') ||
        normalized.contains('email address is already')) {
      return 'Email baru sudah digunakan akun lain.';
    }
    if (normalized.contains('expired')) {
      return 'Tautan verifikasi kedaluwarsa. Minta verifikasi ulang.';
    }
    if (normalized.contains('rate limit')) {
      return 'Terlalu banyak permintaan. Tunggu beberapa saat lalu coba lagi.';
    }
    if (normalized.contains('network') || normalized.contains('socket')) {
      return 'Koneksi gagal. Periksa internet lalu coba kembali.';
    }
    return error.message.isNotEmpty
        ? error.message
        : 'Permintaan akun gagal. Coba kembali.';
  }
}
