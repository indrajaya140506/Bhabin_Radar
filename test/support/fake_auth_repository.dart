import 'dart:async';

import 'package:bhabin_radar/features/auth/data/auth_repository.dart';
import 'package:bhabin_radar/features/auth/models/profile.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.profile = const Profile(
      id: 'test-user',
      fullName: 'Test User',
      email: 'user@example.com',
      phone: '+628123456789',
      role: ProfileRole.user,
      photoUrl: null,
      regionId: null,
    ),
    this.signInFailure,
    this.signOutFailure,
    this.registerCompleter,
    this.registrationResult,
  });

  final Profile profile;
  final AuthFailure? signInFailure;
  final AuthFailure? signOutFailure;
  final Completer<void>? registerCompleter;
  final RegistrationResult? registrationResult;
  int registerCalls = 0;
  String? registeredEmail;
  String? resentEmail;
  String? changedEmail;
  bool signedOut = false;
  bool passwordChanged = false;

  @override
  Future<Profile?> restoreProfile() async => profile;

  @override
  Future<Profile> signIn({
    required String email,
    required String password,
  }) async {
    if (signInFailure case final failure?) {
      throw failure;
    }
    return profile;
  }

  @override
  Future<RegistrationResult> registerUser({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    registerCalls++;
    registeredEmail = email;
    await registerCompleter?.future;
    return registrationResult ?? RegistrationResult.confirmationRequired(email);
  }

  @override
  Future<void> resendSignupVerification(String email) async {
    resentEmail = email;
  }

  @override
  Future<void> changeEmail(String newEmail) async {
    changedEmail = newEmail;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    passwordChanged = true;
  }

  @override
  Future<void> signOut() async {
    if (signOutFailure case final failure?) {
      throw failure;
    }
    signedOut = true;
  }
}
