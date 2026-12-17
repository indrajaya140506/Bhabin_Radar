import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bhabin_radar/app/routing/session_provider.dart';
import 'package:bhabin_radar/features/auth/models/profile.dart';
import 'package:bhabin_radar/features/auth/presentation/providers/auth_provider.dart';
import 'package:bhabin_radar/features/profile/data/profile_repository.dart';
import 'package:bhabin_radar/features/profile/presentation/screens/admin_change_password_screen.dart';
import 'package:bhabin_radar/features/profile/presentation/screens/admin_profile_edit_screen.dart';
import 'package:bhabin_radar/features/profile/presentation/screens/admin_profile_screen.dart';
import 'package:bhabin_radar/features/profile/presentation/providers/admin_profile_provider.dart';
import '../../support/fake_auth_repository.dart';

class _AdminProfileRepository implements ProfileRepository {
  _AdminProfileRepository({this.updateFailure});

  final ProfileFailure? updateFailure;
  String? savedName;
  String? savedPhone;

  @override
  Future<Profile> fetchOwnProfile() async => _adminProfile;

  @override
  Future<Profile> updateOwnProfile({
    required String fullName,
    required String phone,
    String? photoUrl,
  }) async {
    if (updateFailure case final failure?) {
      throw failure;
    }
    savedName = fullName;
    savedPhone = phone;
    return Profile(
      id: _adminProfile.id,
      fullName: fullName,
      email: _adminProfile.email,
      phone: phone,
      role: _adminProfile.role,
      photoUrl: photoUrl ?? _adminProfile.photoUrl,
      regionId: _adminProfile.regionId,
    );
  }

  @override
  Future<void> requestEmailChange(String newEmail) async {}

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<String?> createSignedPhotoUrl(String photoPath) async => null;

  @override
  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String fileExtension,
  }) async => 'profiles/${_adminProfile.id}/avatar.$fileExtension';
}

void main() {
  group('AdminProfileScreen', () {
    testWidgets('shows own profile fields without exposing private photo URL', (
      tester,
    ) async {
      final authProvider = await _createAuthProvider(_adminProfile);
      addTearDown(authProvider.dispose);

      await tester.pumpWidget(_app(authProvider, const AdminProfileScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Nama petugas'), findsOneWidget);
      expect(find.text('Wahyu Admin'), findsOneWidget);
      expect(find.text('admin@example.com'), findsOneWidget);
      expect(find.text('+628123456789'), findsOneWidget);
      expect(find.text('5171010'), findsOneWidget);
      expect(
        find.text('Foto profil privat menunggu integrasi Storage.'),
        findsOneWidget,
      );
      expect(find.text('https://private.example/photo.jpg'), findsNothing);
    });

    testWidgets('does not show an Admin profile to a User session', (
      tester,
    ) async {
      final authProvider = await _createAuthProvider(_userProfile);
      addTearDown(authProvider.dispose);

      await tester.pumpWidget(_app(authProvider, const AdminProfileScreen()));
      await tester.pumpAndSettle();

      expect(
        find.text('Sesi ini tidak memiliki akses ke profil Admin.'),
        findsOneWidget,
      );
      expect(find.text('user@example.com'), findsNothing);
    });
  });

  group('AdminProfileEditScreen', () {
    testWidgets('validates required fields and saves only editable fields', (
      tester,
    ) async {
      final authProvider = await _createAuthProvider(_adminProfile);
      addTearDown(authProvider.dispose);
      final profileRepository = _AdminProfileRepository();

      await tester.pumpWidget(
        _app(
          authProvider,
          const AdminProfileEditScreen(),
          profileRepository: profileRepository,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('admin-profile-full-name')),
        '',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('admin-profile-save')),
      );
      await tester.tap(find.byKey(const ValueKey('admin-profile-save')));
      await tester.pumpAndSettle();

      expect(find.text('Nama petugas wajib diisi'), findsOneWidget);
      expect(profileRepository.savedName, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('admin-profile-full-name')),
        'Wahyu Baru',
      );
      await tester.enterText(
        find.byKey(const ValueKey('admin-profile-phone')),
        '',
      );
      await tester.tap(find.byKey(const ValueKey('admin-profile-save')));
      await tester.pumpAndSettle();
      expect(find.text('Nomor telepon wajib diisi'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('admin-profile-phone')),
        '+628987654321',
      );
      await tester.tap(find.byKey(const ValueKey('admin-profile-save')));
      await tester.pumpAndSettle();

      expect(profileRepository.savedName, 'Wahyu Baru');
      expect(profileRepository.savedPhone, '+628987654321');
      expect(find.text('Profil berhasil disimpan.'), findsOneWidget);
      expect(find.text('Kode wilayah tugas'), findsOneWidget);
      expect(find.text('Role'), findsOneWidget);
      expect(find.byType(DropdownButton<String>), findsNothing);
    });

    testWidgets('shows repository failures when saving the profile', (
      tester,
    ) async {
      final authProvider = await _createAuthProvider(_adminProfile);
      addTearDown(authProvider.dispose);
      final profileRepository = _AdminProfileRepository(
        updateFailure: const ProfileFailure('Profil tidak dapat disimpan.'),
      );
      await tester.pumpWidget(
        _app(
          authProvider,
          const AdminProfileEditScreen(),
          profileRepository: profileRepository,
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('admin-profile-save')),
      );
      await tester.tap(find.byKey(const ValueKey('admin-profile-save')));
      await tester.pumpAndSettle();

      expect(find.text('Profil tidak dapat disimpan.'), findsOneWidget);
    });
  });

  testWidgets('Admin change-password screen reuses the Auth flow', (
    tester,
  ) async {
    final authProvider = await _createAuthProvider(_adminProfile);
    addTearDown(authProvider.dispose);

    await tester.pumpWidget(
      _app(authProvider, const AdminChangePasswordScreen()),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('change-password-screen')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('change-password-current')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('change-password-submit')),
      findsOneWidget,
    );
  });

  testWidgets('Admin change-password screen blocks a User session', (
    tester,
  ) async {
    final authProvider = await _createAuthProvider(_userProfile);
    addTearDown(authProvider.dispose);

    await tester.pumpWidget(
      _app(authProvider, const AdminChangePasswordScreen()),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Sesi ini tidak memiliki akses untuk mengubah password Admin.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('change-password-screen')), findsNothing);
  });
}

Future<AuthProvider> _createAuthProvider(Profile profile) async {
  final provider = AuthProvider(
    repository: FakeAuthRepository(profile: profile),
    sessionProvider: SessionProvider(),
  );
  await provider.initialize();
  return provider;
}

Widget _app(
  AuthProvider authProvider,
  Widget screen, {
  ProfileRepository? profileRepository,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
      ChangeNotifierProvider<AdminProfileProvider>(
        create: (_) => AdminProfileProvider(
          repository: profileRepository ?? _AdminProfileRepository(),
          onProfileUpdated: authProvider.applyProfileUpdate,
        ),
      ),
    ],
    child: MaterialApp(home: Scaffold(body: screen)),
  );
}

const _adminProfile = Profile(
  id: 'admin-1',
  fullName: 'Wahyu Admin',
  email: 'admin@example.com',
  phone: '+628123456789',
  role: ProfileRole.admin,
  photoUrl: 'https://private.example/photo.jpg',
  regionId: '5171010',
);

const _userProfile = Profile(
  id: 'user-1',
  fullName: 'User Contoh',
  email: 'user@example.com',
  phone: '+628123456789',
  role: ProfileRole.user,
  photoUrl: null,
  regionId: null,
);
