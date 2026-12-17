import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bhabin_radar/app/routing/session_provider.dart';
import 'package:bhabin_radar/features/auth/models/profile.dart';
import 'package:bhabin_radar/features/auth/presentation/providers/auth_provider.dart';
import 'package:bhabin_radar/features/profile/presentation/screens/admin_change_password_screen.dart';
import 'package:bhabin_radar/features/profile/presentation/screens/admin_profile_edit_screen.dart';
import 'package:bhabin_radar/features/profile/presentation/screens/admin_profile_screen.dart';
import '../../support/fake_auth_repository.dart';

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
      String? savedName;
      String? savedPhone;

      await tester.pumpWidget(
        _app(
          authProvider,
          AdminProfileEditScreen(
            onSave: ({required fullName, required phone}) async {
              savedName = fullName;
              savedPhone = phone;
            },
          ),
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
      expect(savedName, isNull);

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

      expect(savedName, 'Wahyu Baru');
      expect(savedPhone, '+628987654321');
      expect(find.text('Profil berhasil disimpan.'), findsOneWidget);
      expect(find.text('Kode wilayah tugas'), findsOneWidget);
      expect(find.text('Role'), findsOneWidget);
      expect(find.byType(DropdownButton<String>), findsNothing);
    });

    testWidgets('shows save failures and blocks saving without T13 callback', (
      tester,
    ) async {
      final authProvider = await _createAuthProvider(_adminProfile);
      addTearDown(authProvider.dispose);
      await tester.pumpWidget(
        _app(
          authProvider,
          AdminProfileEditScreen(
            onSave: ({required fullName, required phone}) async {
              throw const AdminProfileSaveFailure(
                'Profil tidak dapat disimpan.',
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('admin-profile-save')),
      );
      await tester.tap(find.byKey(const ValueKey('admin-profile-save')));
      await tester.pumpAndSettle();

      expect(find.text('Profil tidak dapat disimpan.'), findsOneWidget);

      await tester.pumpWidget(
        _app(authProvider, const AdminProfileEditScreen()),
      );
      await tester.pumpAndSettle();
      final saveButton = tester.widget<FilledButton>(
        find.byKey(const ValueKey('admin-profile-save')),
      );
      expect(saveButton.onPressed, isNull);
      expect(
        find.byKey(const ValueKey('admin-profile-save-blocked')),
        findsOneWidget,
      );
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

Widget _app(AuthProvider authProvider, Widget screen) {
  return ChangeNotifierProvider<AuthProvider>.value(
    value: authProvider,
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
