import 'package:flutter/foundation.dart';

import '../../../../app/screens/auth_form_validators.dart';
import '../../../auth/models/profile.dart';
import '../../data/profile_repository.dart';

class AdminProfileProvider extends ChangeNotifier {
  AdminProfileProvider({
    required ProfileRepository repository,
    required bool Function(Profile) onProfileUpdated,
  }) : _repository = repository,
       _onProfileUpdated = onProfileUpdated;

  final ProfileRepository _repository;
  final bool Function(Profile) _onProfileUpdated;

  bool _isSaving = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> saveProfile({
    required String fullName,
    required String phone,
  }) async {
    final nameError = AuthFormValidators.requiredText(
      fullName,
      'Nama petugas',
    );
    if (nameError != null) {
      _errorMessage = nameError;
      _successMessage = null;
      notifyListeners();
      return false;
    }

    final phoneError = AuthFormValidators.phone(phone);
    if (phoneError != null) {
      _errorMessage = phoneError;
      _successMessage = null;
      notifyListeners();
      return false;
    }

    if (_isSaving) {
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final updatedProfile = await _repository.updateOwnProfile(
        fullName: fullName.trim(),
        phone: phone.trim(),
      );
      if (!_onProfileUpdated(updatedProfile)) {
        _errorMessage =
            'Profil berubah atau sesi tidak valid. Muat ulang profil dan coba lagi.';
        return false;
      }

      _successMessage = 'Profil berhasil disimpan.';
      return true;
    } on ProfileFailure catch (failure) {
      _errorMessage = failure.message;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
