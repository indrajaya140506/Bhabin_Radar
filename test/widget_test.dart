import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bhabin_radar/app/app.dart';
import 'package:bhabin_radar/app/routing/app_routes.dart';
import 'package:bhabin_radar/app/routing/session_provider.dart';
import 'package:bhabin_radar/features/auth/data/auth_repository.dart';
import 'package:bhabin_radar/features/auth/models/profile.dart';
import 'features/dashboards/fake_dashboard_repository.dart';
import 'support/fake_auth_repository.dart';

void main() {
  testWidgets('app opens the public login form', (tester) async {
    await tester.pumpWidget(
      BhabinRadarApp.forTesting(authRepository: FakeAuthRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
    expect(find.byKey(const ValueKey('login-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('login-password')), findsOneWidget);
    expect(find.byKey(const ValueKey('register-submit')), findsNothing);
  });

  testWidgets('login validates input and never claims authentication success', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    await tester.pumpWidget(
      BhabinRadarApp.forTesting(
        authRepository: repository,
        dashboardRepository: FakeDashboardRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
    expect(find.byKey(const ValueKey('login-submit-message')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('login-email')),
      'user@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'test-password',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('user-dashboard-screen')), findsOneWidget);
  });

  testWidgets('registration is User-only and does not claim account creation', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    await tester.pumpWidget(
      BhabinRadarApp.forTesting(authRepository: repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-register')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('register-full-name')), findsOneWidget);
    expect(find.byKey(const ValueKey('register-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('register-phone')), findsOneWidget);
    expect(find.byKey(const ValueKey('register-password')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('register-confirm-password')),
      findsOneWidget,
    );
    expect(find.byType(DropdownButton<String>), findsNothing);
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('register-full-name')),
      'Test User',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-email')),
      'indra@gmail.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-phone')),
      '+628123456789',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-password')),
      'test-password',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm-password')),
      'test-password',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('register-submit')));
    await tester.tap(find.byKey(const ValueKey('register-submit')));
    await tester.pumpAndSettle();

    expect(
      find.text('Username @gmail.com minimal 6 karakter.'),
      findsOneWidget,
    );
    expect(repository.registerCalls, 0);

    await tester.enterText(
      find.byKey(const ValueKey('register-email')),
      '  InDra01\u200B@gmail.com\uFEFF ',
    );
    await tester.tap(find.byKey(const ValueKey('register-submit')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Confirm email di server Supabase masih aktif'),
      findsOneWidget,
    );
    expect(repository.registeredEmail, 'indra01@gmail.com');
    expect(find.text('Alamat: indra01@gmail.com'), findsOneWidget);
    expect(find.byKey(const ValueKey('resend-verification')), findsOneWidget);
  });

  testWidgets('registration with a session navigates to the User dashboard', (
    tester,
  ) async {
    const profile = Profile(
      id: 'registered-user',
      fullName: 'Test User',
      email: 'user123@gmail.com',
      phone: '+628123456789',
      role: ProfileRole.user,
      photoUrl: null,
      regionId: null,
    );
    final repository = FakeAuthRepository(
      registrationResult: RegistrationResult.authenticated(profile),
    );
    await tester.pumpWidget(
      BhabinRadarApp.forTesting(
        authRepository: repository,
        dashboardRepository: FakeDashboardRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-register')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('register-full-name')),
      'Test User',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-email')),
      profile.email,
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-phone')),
      '+628123456789',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-password')),
      'test-password',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm-password')),
      'test-password',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('register-submit')));
    await tester.tap(find.byKey(const ValueKey('register-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('user-dashboard-screen')), findsOneWidget);
    expect(find.byKey(const ValueKey('resend-verification')), findsNothing);
  });

  testWidgets('password change validates inputs and preserves the session', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    await tester.pumpWidget(
      BhabinRadarApp.forTesting(
        initialSession: const AppSession(role: AppRole.user),
        initialLocation: AppRoutes.changePassword,
        authRepository: repository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('change-password-submit')),
    );
    await tester.tap(find.byKey(const ValueKey('change-password-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Password lama wajib diisi'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('change-password-current')),
      'old-password',
    );
    await tester.enterText(
      find.byKey(const ValueKey('change-password-new')),
      'new-password',
    );
    await tester.enterText(
      find.byKey(const ValueKey('change-password-confirm')),
      'new-password',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('change-password-submit')),
    );
    await tester.tap(find.byKey(const ValueKey('change-password-submit')));
    await tester.pumpAndSettle();

    expect(repository.passwordChanged, isTrue);
    expect(
      find.text('Password berhasil diubah. Sesi Anda tetap aktif.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('change-password-screen')),
      findsOneWidget,
    );
  });

  testWidgets(
    'email change shows pending verification, not immediate success',
    (tester) async {
      final repository = FakeAuthRepository();
      await tester.pumpWidget(
        BhabinRadarApp.forTesting(
          initialSession: const AppSession(role: AppRole.user),
          initialLocation: AppRoutes.changeEmail,
          authRepository: repository,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('change-email-new')),
        'new@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('change-email-confirm')),
        'new@example.com',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('change-email-submit')),
      );
      await tester.tap(find.byKey(const ValueKey('change-email-submit')));
      await tester.pumpAndSettle();

      expect(repository.changedEmail, 'new@example.com');
      expect(
        find.textContaining('Menunggu verifikasi untuk new@example.com'),
        findsOneWidget,
      );
    },
  );

  testWidgets('logout ends the session and returns to login', (tester) async {
    final repository = FakeAuthRepository();
    await tester.pumpWidget(
      BhabinRadarApp.forTesting(
        initialSession: const AppSession(role: AppRole.user),
        initialLocation: AppRoutes.userProfile,
        authRepository: repository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('logout-button')));
    await tester.pumpAndSettle();

    expect(repository.signedOut, isTrue);
    expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
  });
}
