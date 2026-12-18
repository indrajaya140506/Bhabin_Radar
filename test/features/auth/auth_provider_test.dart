import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:bhabin_radar/app/routing/session_provider.dart';
import 'package:bhabin_radar/features/auth/data/auth_repository.dart';
import 'package:bhabin_radar/features/auth/models/profile.dart';
import 'package:bhabin_radar/features/auth/presentation/providers/auth_provider.dart';
import '../../support/fake_auth_repository.dart';

void main() {
  group('AuthProvider', () {
    test('sets the session from the server profile role after login', () async {
      final sessionProvider = SessionProvider();
      final authProvider = AuthProvider(
        repository: FakeAuthRepository(
          profile: const Profile(
            id: 'admin-id',
            fullName: 'Test Admin',
            email: 'admin@example.com',
            phone: null,
            role: ProfileRole.admin,
            photoUrl: null,
            regionId: 'TEST_REGION',
          ),
        ),
        sessionProvider: sessionProvider,
      );
      addTearDown(authProvider.dispose);
      addTearDown(sessionProvider.dispose);

      await authProvider.signIn(
        email: 'admin@example.com',
        password: 'valid-password',
      );

      expect(sessionProvider.session?.role, AppRole.admin);
      expect(authProvider.errorMessage, isNull);
      expect(authProvider.isLoading, isFalse);
    });

    test(
      'applies profile updates without allowing role or region changes',
      () async {
        const profile = Profile(
          id: 'admin-id',
          fullName: 'Test Admin',
          email: 'admin@example.com',
          phone: '+628123456789',
          role: ProfileRole.admin,
          photoUrl: null,
          regionId: '510806',
        );
        final sessionProvider = SessionProvider();
        final authProvider = AuthProvider(
          repository: FakeAuthRepository(profile: profile),
          sessionProvider: sessionProvider,
        );
        addTearDown(authProvider.dispose);
        addTearDown(sessionProvider.dispose);
        await authProvider.initialize();

        expect(
          authProvider.applyProfileUpdate(
            const Profile(
              id: 'admin-id',
              fullName: 'Admin Baru',
              email: 'admin@example.com',
              phone: '+628987654321',
              role: ProfileRole.admin,
              photoUrl: null,
              regionId: '510806',
            ),
          ),
          isTrue,
        );
        expect(authProvider.profile?.fullName, 'Admin Baru');

        expect(
          authProvider.applyProfileUpdate(
            const Profile(
              id: 'admin-id',
              fullName: 'Admin Lintas Wilayah',
              email: 'admin@example.com',
              phone: '+628987654321',
              role: ProfileRole.admin,
              photoUrl: null,
              regionId: '510801',
            ),
          ),
          isFalse,
        );
        expect(authProvider.profile?.regionId, '510806');
      },
    );

    test('keeps unauthenticated state and surfaces login errors', () async {
      final sessionProvider = SessionProvider();
      final authProvider = AuthProvider(
        repository: FakeAuthRepository(
          signInFailure: const AuthFailure('Email atau password tidak cocok.'),
        ),
        sessionProvider: sessionProvider,
      );
      addTearDown(authProvider.dispose);
      addTearDown(sessionProvider.dispose);

      await authProvider.signIn(
        email: 'user@example.com',
        password: 'incorrect',
      );

      expect(sessionProvider.session, isNull);
      expect(authProvider.errorMessage, 'Email atau password tidak cocok.');
      expect(authProvider.isLoading, isFalse);
    });

    test(
      'registration reports when server confirmation is still required',
      () async {
        final sessionProvider = SessionProvider();
        final repository = FakeAuthRepository();
        final authProvider = AuthProvider(
          repository: repository,
          sessionProvider: sessionProvider,
        );
        addTearDown(authProvider.dispose);
        addTearDown(sessionProvider.dispose);

        await authProvider.registerUser(
          fullName: 'Test User',
          email: 'user@example.com',
          phone: '+628123456789',
          password: 'password',
        );

        expect(authProvider.pendingVerification?.email, 'user@example.com');
        expect(sessionProvider.session, isNull);
        expect(
          authProvider.successMessage,
          contains('Confirm email di server Supabase masih aktif'),
        );

        await authProvider.resendVerificationEmail();

        expect(repository.resentEmail, 'user@example.com');
        expect(
          authProvider.successMessage,
          'Email verifikasi telah dikirim ulang.',
        );
      },
    );

    test('registration with a session completes sign-in', () async {
      const profile = Profile(
        id: 'registered-user',
        fullName: 'Test User',
        email: 'user123@gmail.com',
        phone: '+628123456789',
        role: ProfileRole.user,
        photoUrl: null,
        regionId: null,
      );
      final sessionProvider = SessionProvider();
      final authProvider = AuthProvider(
        repository: FakeAuthRepository(
          registrationResult: RegistrationResult.authenticated(profile),
        ),
        sessionProvider: sessionProvider,
      );
      addTearDown(authProvider.dispose);
      addTearDown(sessionProvider.dispose);

      await authProvider.registerUser(
        fullName: 'Test User',
        email: profile.email,
        phone: '+628123456789',
        password: 'password',
      );

      expect(authProvider.profile, profile);
      expect(authProvider.pendingVerification, isNull);
      expect(
        authProvider.successMessage,
        'Registrasi berhasil. Anda sudah masuk.',
      );
      expect(sessionProvider.session, const AppSession(role: AppRole.user));
    });

    test('registration blocks duplicate requests while submitting', () async {
      final sessionProvider = SessionProvider();
      final registerCompleter = Completer<void>();
      final repository = FakeAuthRepository(
        registerCompleter: registerCompleter,
      );
      final authProvider = AuthProvider(
        repository: repository,
        sessionProvider: sessionProvider,
      );
      addTearDown(authProvider.dispose);
      addTearDown(sessionProvider.dispose);

      final firstSubmission = authProvider.registerUser(
        fullName: 'Test User',
        email: 'user123@gmail.com',
        phone: '+628123456789',
        password: 'password',
      );
      expect(authProvider.isLoading, isTrue);
      await authProvider.registerUser(
        fullName: 'Test User',
        email: 'seconduser@gmail.com',
        phone: '+628123456789',
        password: 'password',
      );
      expect(repository.registerCalls, 1);

      registerCompleter.complete();
      await firstSubmission;
      expect(authProvider.isLoading, isFalse);
      expect(repository.registerCalls, 1);
    });

    test(
      'password change succeeds without clearing the current session',
      () async {
        final sessionProvider = SessionProvider(
          initialSession: const AppSession(role: AppRole.user),
        );
        final repository = FakeAuthRepository();
        final authProvider = AuthProvider(
          repository: repository,
          sessionProvider: sessionProvider,
        );
        addTearDown(authProvider.dispose);
        addTearDown(sessionProvider.dispose);

        await authProvider.changePassword(
          currentPassword: 'old-password',
          newPassword: 'new-password',
        );

        expect(repository.passwordChanged, isTrue);
        expect(sessionProvider.session?.role, AppRole.user);
        expect(
          authProvider.successMessage,
          'Password berhasil diubah. Sesi Anda tetap aktif.',
        );
      },
    );

    test('logout clears the session only after repository success', () async {
      final sessionProvider = SessionProvider(
        initialSession: const AppSession(role: AppRole.user),
      );
      final repository = FakeAuthRepository();
      final authProvider = AuthProvider(
        repository: repository,
        sessionProvider: sessionProvider,
      );
      addTearDown(authProvider.dispose);
      addTearDown(sessionProvider.dispose);

      await authProvider.signOut();

      expect(repository.signedOut, isTrue);
      expect(sessionProvider.session, isNull);
      expect(sessionProvider.isAuthenticated, isFalse);
    });
  });
}
