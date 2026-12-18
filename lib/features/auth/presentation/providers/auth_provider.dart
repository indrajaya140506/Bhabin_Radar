import 'package:flutter/foundation.dart';

import '../../../../app/routing/session_provider.dart';
import '../../data/auth_repository.dart';
import '../../models/profile.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthRepository repository,
    required SessionProvider sessionProvider,
  }) : _repository = repository,
       _sessionProvider = sessionProvider;

  final AuthRepository _repository;
  final SessionProvider _sessionProvider;

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  PendingEmailVerification? _pendingVerification;
  String? _pendingEmailChange;
  Profile? _profile;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  PendingEmailVerification? get pendingVerification => _pendingVerification;
  String? get pendingEmailChange => _pendingEmailChange;
  Profile? get profile => _profile;

  Future<void> initialize() async {
    _setLoading(true);
    _sessionProvider.setLoading(true);
    try {
      _profile = await _repository.restoreProfile();
      _setSessionFromProfile(_profile);
    } on AuthFailure catch (failure) {
      _profile = null;
      _errorMessage = failure.message;
      _sessionProvider.setSession(null);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    _beginOperation();
    try {
      _profile = await _repository.signIn(email: email, password: password);
      _pendingVerification = null;
      _setSessionFromProfile(_profile);
    } on AuthFailure catch (failure) {
      _errorMessage = failure.message;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> registerUser({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    if (_isLoading) {
      return;
    }
    _pendingVerification = null;
    _beginOperation();
    try {
      final result = await _repository.registerUser(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      );
      final profile = result.profile;
      if (profile == null) {
        _pendingVerification = PendingEmailVerification(result.email);
        _successMessage =
            'Akun berhasil dibuat, tetapi Confirm email di server Supabase masih aktif. Nonaktifkan Confirm email di Supabase Auth untuk login langsung.';
      } else {
        _profile = profile;
        _setSessionFromProfile(profile);
        _successMessage = 'Registrasi berhasil. Anda sudah masuk.';
      }
    } on AuthFailure catch (failure) {
      _errorMessage = failure.message;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> resendVerificationEmail() async {
    final pendingEmail = _pendingVerification?.email;
    if (pendingEmail == null) {
      _errorMessage = 'Tidak ada email registrasi yang menunggu verifikasi.';
      notifyListeners();
      return;
    }

    _beginOperation();
    try {
      await _repository.resendSignupVerification(pendingEmail);
      _successMessage = 'Email verifikasi telah dikirim ulang.';
    } on AuthFailure catch (failure) {
      _errorMessage = failure.message;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> requestEmailChange(String newEmail) async {
    _pendingEmailChange = null;
    _beginOperation();
    try {
      await _repository.changeEmail(newEmail);
      _pendingEmailChange = newEmail.trim();
      _successMessage =
          'Permintaan perubahan email menunggu konfirmasi. Email lama tetap aktif sampai verifikasi selesai.';
    } on AuthFailure catch (failure) {
      _errorMessage = failure.message;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _beginOperation();
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      _successMessage = 'Password berhasil diubah. Sesi Anda tetap aktif.';
    } on AuthFailure catch (failure) {
      _errorMessage = failure.message;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _beginOperation();
    try {
      await _repository.signOut();
      _profile = null;
      _pendingEmailChange = null;
      _pendingVerification = null;
      _sessionProvider.setSession(null);
    } on AuthFailure catch (failure) {
      _errorMessage = failure.message;
    } finally {
      _setLoading(false);
    }
  }

  bool applyProfileUpdate(Profile updatedProfile) {
    final currentProfile = _profile;
    if (currentProfile == null ||
        updatedProfile.id != currentProfile.id ||
        updatedProfile.role != currentProfile.role ||
        updatedProfile.regionId != currentProfile.regionId) {
      return false;
    }

    _profile = updatedProfile;
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void _beginOperation() {
    _errorMessage = null;
    _successMessage = null;
    _setLoading(true);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setSessionFromProfile(Profile? profile) {
    final session = switch (profile?.role) {
      ProfileRole.user => const AppSession(role: AppRole.user),
      ProfileRole.admin => const AppSession(role: AppRole.admin),
      null => null,
    };
    _sessionProvider.setSession(session);
  }
}
