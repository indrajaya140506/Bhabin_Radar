import 'package:flutter/foundation.dart';

import '../../../auth/models/profile.dart';
import '../../data/profile_repository.dart';

abstract final class ProfileFormValidators {
  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }
    final normalized = value.trim();
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(normalized)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor telepon wajib diisi';
    }
    final compact = value.trim().replaceAll(RegExp(r'[\s-]'), '');
    final phonePattern = RegExp(r'^\+?[0-9]{8,15}$');
    if (!phonePattern.hasMatch(compact)) {
      return 'Format nomor telepon tidak valid';
    }
    return null;
  }
}

class UserProfileProvider extends ChangeNotifier {
  UserProfileProvider({required ProfileRepository repository})
    : _repository = repository;

  final ProfileRepository _repository;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _isChangingPassword = false;
  Profile? _profile;
  String? _signedPhotoUrl;
  String? _photoErrorMessage;
  String? _errorMessage;
  String? _successMessage;
  String? _pendingEmailChange;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isChangingPassword => _isChangingPassword;
  Profile? get profile => _profile;
  String? get signedPhotoUrl => _signedPhotoUrl;
  String? get photoErrorMessage => _photoErrorMessage;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  String? get pendingEmailChange => _pendingEmailChange;

  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    _photoErrorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final loaded = await _repository.fetchOwnProfile();
      _profile = loaded;
      await _loadSignedPhoto(loaded.photoUrl);
    } on ProfileFailure catch (failure) {
      _profile = null;
      _signedPhotoUrl = null;
      _errorMessage = failure.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveProfile({
    required String fullName,
    required String phone,
    String? newEmail,
    Uint8List? photoBytes,
    String? photoExtension,
  }) async {
    final nameError = ProfileFormValidators.fullName(fullName);
    if (nameError != null) {
      _errorMessage = nameError;
      _successMessage = null;
      notifyListeners();
      return false;
    }

    final phoneError = ProfileFormValidators.phone(phone);
    if (phoneError != null) {
      _errorMessage = phoneError;
      _successMessage = null;
      notifyListeners();
      return false;
    }

    final trimmedNewEmail = newEmail?.trim();
    final hasEmailChange =
        trimmedNewEmail != null &&
        trimmedNewEmail.isNotEmpty &&
        trimmedNewEmail != _profile?.email;
    if (hasEmailChange) {
      final emailError = ProfileFormValidators.email(trimmedNewEmail);
      if (emailError != null) {
        _errorMessage = emailError;
        _successMessage = null;
        notifyListeners();
        return false;
      }
    }

    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    _photoErrorMessage = null;
    notifyListeners();

    try {
      String? uploadedPhotoPath;
      if (photoBytes != null && photoExtension != null) {
        uploadedPhotoPath = await _repository.uploadProfilePhoto(
          bytes: photoBytes,
          fileExtension: photoExtension,
        );
      }

      final updated = await _repository.updateOwnProfile(
        fullName: fullName.trim(),
        phone: phone.trim(),
        photoUrl: uploadedPhotoPath,
      );
      _profile = updated;
      await _loadSignedPhoto(updated.photoUrl);

      if (hasEmailChange) {
        await _repository.requestEmailChange(trimmedNewEmail);
        _pendingEmailChange = trimmedNewEmail;
        _successMessage =
            'Profil diperbarui. Perubahan email menunggu verifikasi ke $trimmedNewEmail; email lama tetap aktif hingga dikonfirmasi.';
      } else {
        _successMessage = 'Profil berhasil diperbarui.';
      }
      return true;
    } on ProfileFailure catch (failure) {
      _errorMessage = failure.message;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _isChangingPassword = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      _successMessage = 'Password berhasil diubah. Sesi Anda tetap aktif.';
      return true;
    } on ProfileFailure catch (failure) {
      _errorMessage = failure.message;
      return false;
    } finally {
      _isChangingPassword = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  Future<void> _loadSignedPhoto(String? photoPath) async {
    if (photoPath == null || photoPath.trim().isEmpty) {
      _signedPhotoUrl = null;
      _photoErrorMessage = null;
      return;
    }
    try {
      _signedPhotoUrl = await _repository.createSignedPhotoUrl(photoPath);
      _photoErrorMessage = null;
    } on ProfileFailure catch (failure) {
      _signedPhotoUrl = null;
      _photoErrorMessage = failure.message;
    }
  }
}
