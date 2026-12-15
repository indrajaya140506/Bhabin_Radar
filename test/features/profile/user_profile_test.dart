import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bhabin_radar/features/auth/models/profile.dart';
import 'package:bhabin_radar/features/profile/data/profile_repository.dart';
import 'package:bhabin_radar/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:bhabin_radar/features/profile/presentation/screens/user_change_password_screen.dart';
import 'package:bhabin_radar/features/profile/presentation/screens/user_profile_edit_screen.dart';
import 'package:bhabin_radar/features/profile/presentation/screens/user_profile_screen.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({
    this.storedProfile = const Profile(
      id: 'user-1',
      fullName: 'Budi Santoso',
      email: 'budi@example.com',
      phone: '+6281234567890',
      role: ProfileRole.user,
      photoUrl: 'profiles/user-1/avatar.jpg',
      regionId: null,
    ),
    this.fetchFailure,
    this.updateFailure,
    this.signedUrlFailure,
    this.changePasswordFailure,
  });

  Profile storedProfile;
  ProfileFailure? fetchFailure;
  ProfileFailure? updateFailure;
  ProfileFailure? signedUrlFailure;
  ProfileFailure? changePasswordFailure;

  String? requestedEmailChange;
  bool updateIncludedRoleOrRegion = false;
  bool passwordChanged = false;
  String? uploadedPhotoPath;

  @override
  Future<Profile> fetchOwnProfile() async {
    if (fetchFailure case final failure?) {
      throw failure;
    }
    return storedProfile;
  }

  @override
  Future<Profile> updateOwnProfile({
    required String fullName,
    required String phone,
    String? photoUrl,
  }) async {
    if (updateFailure case final failure?) {
      throw failure;
    }
    storedProfile = Profile(
      id: storedProfile.id,
      fullName: fullName,
      email: storedProfile.email,
      phone: phone,
      role: storedProfile.role,
      photoUrl: photoUrl ?? storedProfile.photoUrl,
      regionId: storedProfile.regionId,
    );
    return storedProfile;
  }

  @override
  Future<void> requestEmailChange(String newEmail) async {
    requestedEmailChange = newEmail;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (changePasswordFailure case final failure?) {
      throw failure;
    }
    passwordChanged = true;
  }

  @override
  Future<String?> createSignedPhotoUrl(String photoPath) async {
    if (signedUrlFailure case final failure?) {
      throw failure;
    }
    if (photoPath.trim().isEmpty) {
      return null;
    }
    return 'https://signed.example.test/$photoPath';
  }

  @override
  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String fileExtension,
  }) async {
    final ext = fileExtension.toLowerCase();
    if (ext != 'jpg' && ext != 'jpeg' && ext != 'png') {
      throw const ProfileFailure('Format foto harus JPG, JPEG, atau PNG.');
    }
    if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
      throw const ProfileFailure('Ukuran foto maksimal 5 MB.');
    }
    uploadedPhotoPath = 'profiles/${storedProfile.id}/avatar.$ext';
    return uploadedPhotoPath!;
  }
}

void main() {
  group('ProfileFormValidators', () {
    test('validates full name, email, and phone formats', () {
      expect(ProfileFormValidators.fullName(''), isNotNull);
      expect(ProfileFormValidators.fullName('Budi Santoso'), isNull);

      expect(ProfileFormValidators.email('budi'), isNotNull);
      expect(ProfileFormValidators.email('budi@example.com'), isNull);

      expect(ProfileFormValidators.phone(''), isNotNull);
      expect(ProfileFormValidators.phone('12345'), isNotNull);
      expect(ProfileFormValidators.phone('abc123456'), isNotNull);
      expect(ProfileFormValidators.phone('+6281234567890'), isNull);
      expect(ProfileFormValidators.phone('0812-3456-7890'), isNull);
    });
  });

  group('UserProfileProvider', () {
    test('loads profile and signed photo URL', () async {
      final repo = FakeProfileRepository();
      final provider = UserProfileProvider(repository: repo);

      await provider.loadProfile();

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.profile?.fullName, 'Budi Santoso');
      expect(
        provider.signedPhotoUrl,
        'https://signed.example.test/profiles/user-1/avatar.jpg',
      );
      expect(provider.photoErrorMessage, isNull);
    });

    test('keeps profile data when private photo signed URL fails', () async {
      final repo = FakeProfileRepository(
        signedUrlFailure: const ProfileFailure('Gagal memuat foto privat'),
      );
      final provider = UserProfileProvider(repository: repo);

      await provider.loadProfile();

      expect(provider.profile?.fullName, 'Budi Santoso');
      expect(provider.signedPhotoUrl, isNull);
      expect(provider.photoErrorMessage, 'Gagal memuat foto privat');
    });

    test(
      'updates allowed fields, uploads private photo, and keeps role',
      () async {
        final repo = FakeProfileRepository();
        final provider = UserProfileProvider(repository: repo);
        await provider.loadProfile();

        final ok = await provider.saveProfile(
          fullName: 'Budi Pratama',
          phone: '081298765432',
          newEmail: 'budi.baru@example.com',
          photoBytes: Uint8List.fromList([1, 2, 3, 4]),
          photoExtension: 'png',
        );

        expect(ok, isTrue);
        expect(provider.profile?.fullName, 'Budi Pratama');
        expect(provider.profile?.phone, '081298765432');
        expect(provider.profile?.role, ProfileRole.user);
        expect(provider.profile?.email, 'budi@example.com');
        expect(provider.pendingEmailChange, 'budi.baru@example.com');
        expect(repo.requestedEmailChange, 'budi.baru@example.com');
        expect(repo.uploadedPhotoPath, 'profiles/user-1/avatar.png');
      },
    );

    test('rejects invalid phone without calling repository', () async {
      final repo = FakeProfileRepository();
      final provider = UserProfileProvider(repository: repo);
      await provider.loadProfile();

      final ok = await provider.saveProfile(
        fullName: 'Budi Pratama',
        phone: '123',
      );

      expect(ok, isFalse);
      expect(provider.errorMessage, 'Format nomor telepon tidak valid');
      expect(repo.storedProfile.fullName, 'Budi Santoso');
    });

    test('changePassword handles success and failure', () async {
      final repo = FakeProfileRepository();
      final provider = UserProfileProvider(repository: repo);

      final ok = await provider.changePassword(
        currentPassword: 'old-password',
        newPassword: 'new-password-123',
      );
      expect(ok, isTrue);
      expect(repo.passwordChanged, isTrue);
      expect(provider.successMessage, contains('Sesi Anda tetap aktif'));

      repo.changePasswordFailure = const ProfileFailure(
        'Password lama tidak sesuai.',
      );
      final failed = await provider.changePassword(
        currentPassword: 'wrong',
        newPassword: 'new-password-123',
      );
      expect(failed, isFalse);
      expect(provider.errorMessage, 'Password lama tidak sesuai.');
    });
  });

  group('User profile screens', () {
    testWidgets('UserProfileScreen shows error retry then profile data', (
      tester,
    ) async {
      final repo = FakeProfileRepository(
        fetchFailure: const ProfileFailure('Koneksi terputus'),
        signedUrlFailure: const ProfileFailure('Media privat gagal dimuat'),
      );
      final provider = UserProfileProvider(repository: repo);

      await tester.pumpWidget(
        ChangeNotifierProvider<UserProfileProvider>.value(
          value: provider,
          child: const MaterialApp(home: UserProfileScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('user-profile-error')), findsOneWidget);
      expect(find.text('Koneksi terputus'), findsOneWidget);

      repo.fetchFailure = null;
      await tester.tap(find.byKey(const ValueKey('user-profile-retry')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('user-profile-content')),
        findsOneWidget,
      );
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('budi@example.com'), findsOneWidget);
      expect(find.text('+6281234567890'), findsOneWidget);
      expect(find.text('Media privat gagal dimuat'), findsOneWidget);
      expect(find.text('role'), findsNothing);
    });

    testWidgets('UserProfileEditScreen validates and saves profile changes', (
      tester,
    ) async {
      final repo = FakeProfileRepository(
        signedUrlFailure: const ProfileFailure('Skip network image'),
      );
      final provider = UserProfileProvider(repository: repo);
      await provider.loadProfile();

      await tester.pumpWidget(
        ChangeNotifierProvider<UserProfileProvider>.value(
          value: provider,
          child: const MaterialApp(home: UserProfileEditScreen()),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('edit-profile-full-name')),
        'Budi Wijaya',
      );
      await tester.enterText(
        find.byKey(const ValueKey('edit-profile-email')),
        'wijaya@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('edit-profile-phone')),
        '081234567890',
      );

      await tester.tap(find.byKey(const ValueKey('edit-profile-submit')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('edit-profile-success')),
        findsOneWidget,
      );
      expect(repo.storedProfile.fullName, 'Budi Wijaya');
      expect(repo.requestedEmailChange, 'wijaya@example.com');
    });

    testWidgets('UserChangePasswordScreen validates rules and submits', (
      tester,
    ) async {
      final repo = FakeProfileRepository();
      final provider = UserProfileProvider(repository: repo);

      await tester.pumpWidget(
        ChangeNotifierProvider<UserProfileProvider>.value(
          value: provider,
          child: const MaterialApp(home: UserChangePasswordScreen()),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('user-change-password-current')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const ValueKey('user-change-password-new')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const ValueKey('user-change-password-confirm')),
        'password123',
      );
      await tester.tap(
        find.byKey(const ValueKey('user-change-password-submit')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Password baru harus berbeda dari password lama'),
        findsOneWidget,
      );
      expect(repo.passwordChanged, isFalse);

      await tester.enterText(
        find.byKey(const ValueKey('user-change-password-new')),
        'passwordBaru99',
      );
      await tester.enterText(
        find.byKey(const ValueKey('user-change-password-confirm')),
        'passwordBaru99',
      );
      await tester.tap(
        find.byKey(const ValueKey('user-change-password-submit')),
      );
      await tester.pumpAndSettle();

      expect(repo.passwordChanged, isTrue);
      expect(
        find.byKey(const ValueKey('user-change-password-success')),
        findsOneWidget,
      );
    });
  });
}
