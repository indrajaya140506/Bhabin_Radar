import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bhabin_radar/app/app.dart';
import 'package:bhabin_radar/app/routing/app_routes.dart';
import 'package:bhabin_radar/app/routing/session_provider.dart';
import 'package:bhabin_radar/features/auth/data/auth_repository.dart';
import 'package:bhabin_radar/features/auth/models/profile.dart';
import 'package:bhabin_radar/features/auth/presentation/providers/auth_provider.dart';
import 'package:bhabin_radar/features/dashboards/data/dashboard_repository.dart';
import 'package:bhabin_radar/features/dashboards/models/dashboard_summary.dart';
import 'package:bhabin_radar/features/notifications/data/notification_repository.dart';
import 'package:bhabin_radar/features/notifications/models/app_notification.dart';
import 'package:bhabin_radar/features/profile/data/profile_repository.dart';
import 'package:bhabin_radar/features/reports/data/admin_report_repository.dart';
import 'package:bhabin_radar/features/reports/data/user_report_repository.dart';
import '../../features/dashboards/fake_dashboard_repository.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_admin_report_repository.dart';

class _RouterNotificationRepository implements NotificationRepository {
  @override
  Future<List<AppNotification>> fetchNotifications() async => [
    AppNotification(
      id: 'notification-1',
      userId: 'user-1',
      reportId: 'report-1',
      title: 'Laporan berhasil dikirim',
      message: 'Laporan BR-20261217-0001 telah diterima.',
      isRead: false,
      createdAt: DateTime.utc(2026, 12, 17, 7),
    ),
  ];

  @override
  Future<void> markAsRead(String notificationId) async {}
}

class _RouterUserReportRepository implements UserReportRepository {
  @override
  Future<List<UserReportSummary>> fetchUserReports() async => [
    UserReportSummary(
      id: 'report-1',
      reportNumber: 'BR-20261217-0001',
      reporterId: 'user-1',
      title: 'Laporan uji riwayat',
      category: 'Pencurian',
      status: 'Menunggu Verifikasi',
      createdAt: DateTime.utc(2026, 12, 17),
    ),
  ];

  @override
  Future<UserReportDetail> fetchUserReportDetail(String reportId) {
    throw UnimplementedError();
  }

  @override
  Future<String?> createSignedMediaUrl(String storagePath) async => null;
}

class _RouterProfileRepository implements ProfileRepository {
  static const _profile = Profile(
    id: 'user-1',
    fullName: 'Budi Santoso',
    email: 'budi@example.com',
    phone: '+6281234567890',
    role: ProfileRole.user,
    photoUrl: null,
    regionId: null,
  );

  @override
  Future<Profile> fetchOwnProfile() async => _profile;

  @override
  Future<Profile> updateOwnProfile({
    required String fullName,
    required String phone,
    String? photoUrl,
  }) async => Profile(
    id: _profile.id,
    fullName: fullName,
    email: _profile.email,
    phone: phone,
    role: _profile.role,
    photoUrl: photoUrl ?? _profile.photoUrl,
    regionId: _profile.regionId,
  );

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
  }) async => 'profiles/user-1/avatar.$fileExtension';
}

void main() {
  group('App routing', () {
    testWidgets('User Home loads dashboard data and opens report flows', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        dashboardRepository: FakeDashboardRepository(
          reports: [
            DashboardReportItem(
              id: 'report-home-1',
              reportNumber: 'BR-20261217-0001',
              title: 'Lampu Jalan Padam',
              category: 'Gangguan ketertiban',
              status: DashboardReportStatus.menungguVerifikasi,
              createdAt: DateTime.utc(2026, 12, 17),
              reporterId: 'test-user',
            ),
          ],
        ),
      );

      final authContext = tester.element(find.byType(MaterialApp));
      final authProvider = Provider.of<AuthProvider>(
        authContext,
        listen: false,
      );
      await authProvider.initialize();
      await tester.pumpAndSettle();

      expect(find.text('Halo, Test User'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('user-dashboard-create-report')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('report-form-screen')), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Home'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();

      expect(find.text('Lampu Jalan Padam'), findsOneWidget);
      expect(find.text('Lihat Semua'), findsOneWidget);
      await tester.tap(find.text('Lampu Jalan Padam'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('report-history-list')), findsOneWidget);
    });

    testWidgets(
      'unauthenticated access to a protected route redirects to login',
      (tester) async {
        await _pumpApp(tester, initialLocation: AppRoutes.userHistory);

        expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
        expect(find.byKey(const ValueKey('register-screen')), findsNothing);
      },
    );

    testWidgets('password change route requires an authenticated session', (
      tester,
    ) async {
      await _pumpApp(tester, initialLocation: AppRoutes.changePassword);

      expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('change-password-screen')),
        findsNothing,
      );
    });

    testWidgets('registration is public and returns to login', (tester) async {
      await _pumpApp(tester, initialLocation: AppRoutes.register);

      expect(find.byKey(const ValueKey('register-screen')), findsOneWidget);
      expect(
        find.textContaining('Registrasi Admin tidak tersedia'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byKey(const ValueKey('back-to-login')));
      await tester.tap(find.byKey(const ValueKey('back-to-login')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
    });

    testWidgets('User sees only User destinations and can navigate them', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        initialSession: const AppSession(role: AppRole.user),
        initialLocation: AppRoutes.userHome,
      );

      final navigationBar = find.byType(NavigationBar);
      for (final label in [
        'Home',
        'Laporan',
        'Riwayat',
        'Notifikasi',
        'Profil',
      ]) {
        expect(
          find.descendant(of: navigationBar, matching: find.text(label)),
          findsOneWidget,
        );
      }

      expect(
        find.descendant(of: navigationBar, matching: find.text('Dashboard')),
        findsNothing,
      );
      expect(
        find.descendant(of: navigationBar, matching: find.text('Data Laporan')),
        findsNothing,
      );
      expect(
        find.descendant(of: navigationBar, matching: find.text('Peta Lokasi')),
        findsNothing,
      );

      await tester.tap(
        find.descendant(of: navigationBar, matching: find.text('Riwayat')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('report-history-list')), findsOneWidget);
      expect(find.text('BR-20261217-0001'), findsOneWidget);
      expect(find.text('Laporan uji riwayat'), findsOneWidget);

      await tester.tap(
        find.descendant(of: navigationBar, matching: find.text('Notifikasi')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('notification-list')), findsOneWidget);
      expect(find.text('Laporan berhasil dikirim'), findsOneWidget);
      expect(
        find.text('Laporan BR-20261217-0001 telah diterima.'),
        findsOneWidget,
      );

      await tester.tap(
        find.descendant(of: navigationBar, matching: find.text('Laporan')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('report-form-screen')), findsOneWidget);
      expect(find.byKey(const ValueKey('page-title-Laporan')), findsNothing);
    });

    testWidgets('User profile loads and opens Edit Profil', (tester) async {
      await _pumpApp(
        tester,
        initialSession: const AppSession(role: AppRole.user),
        initialLocation: AppRoutes.userProfile,
        profileRepository: _RouterProfileRepository(),
      );

      expect(
        find.byKey(const ValueKey('user-profile-content')),
        findsOneWidget,
      );
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('budi@example.com'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('user-profile-edit-button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('user-profile-edit-screen')),
        findsOneWidget,
      );
    });

    testWidgets('User profile opens Ubah Password', (tester) async {
      await _pumpApp(
        tester,
        initialSession: const AppSession(role: AppRole.user),
        initialLocation: AppRoutes.userProfile,
        profileRepository: _RouterProfileRepository(),
      );

      await tester.drag(
        find.byKey(const ValueKey('user-profile-content')),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('user-profile-change-password-button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('user-change-password-screen')),
        findsOneWidget,
      );
    });

    testWidgets('Admin sees only Admin destinations', (tester) async {
      await _pumpApp(
        tester,
        initialSession: const AppSession(role: AppRole.admin),
        initialLocation: AppRoutes.adminDashboard,
      );

      final navigationBar = find.byType(NavigationBar);
      for (final label in [
        'Dashboard',
        'Data Laporan',
        'Peta Lokasi',
        'Notifikasi',
        'Profil',
      ]) {
        expect(
          find.descendant(of: navigationBar, matching: find.text(label)),
          findsOneWidget,
        );
      }

      for (final label in ['Home', 'Laporan', 'Riwayat']) {
        expect(
          find.descendant(of: navigationBar, matching: find.text(label)),
          findsNothing,
        );
      }

      await tester.tap(
        find.descendant(of: navigationBar, matching: find.text('Peta Lokasi')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('page-title-Peta Lokasi')),
        findsOneWidget,
      );
    });

    testWidgets('Admin dashboard loads data for its assigned region', (
      tester,
    ) async {
      const adminProfile = Profile(
        id: 'admin-1',
        fullName: 'Aiptu Made',
        email: 'made@example.com',
        phone: '+628111222333',
        role: ProfileRole.admin,
        photoUrl: null,
        regionId: '510806',
      );
      final dashboardRepository = FakeDashboardRepository(
        reports: [
          DashboardReportItem(
            id: 'admin-report-1',
            reportNumber: 'BR-20261217-0001',
            title: 'Gangguan di Buleleng',
            category: 'Keributan',
            status: DashboardReportStatus.menungguVerifikasi,
            createdAt: DateTime.utc(2026, 12, 17, 7),
            reporterId: 'user-1',
            regionId: '510806',
          ),
          DashboardReportItem(
            id: 'admin-report-2',
            reportNumber: 'BR-20261217-0002',
            title: 'Laporan Wilayah Lain',
            category: 'Pencurian',
            status: DashboardReportStatus.selesai,
            createdAt: DateTime.utc(2026, 12, 17, 8),
            reporterId: 'user-2',
            regionId: '510801',
          ),
        ],
        notifications: [
          DashboardNotificationItem(
            id: 'admin-notification-1',
            reportId: 'admin-report-1',
            title: 'Laporan Baru Masuk',
            message: 'Gangguan di Buleleng menunggu verifikasi.',
            isRead: false,
            createdAt: DateTime.utc(2026, 12, 17, 9),
          ),
        ],
      );

      await _pumpApp(
        tester,
        initialSession: const AppSession(role: AppRole.admin),
        initialLocation: AppRoutes.adminDashboard,
        dashboardRepository: dashboardRepository,
        authRepository: FakeAuthRepository(profile: adminProfile),
      );

      final authContext = tester.element(find.byType(MaterialApp));
      final authProvider = Provider.of<AuthProvider>(
        authContext,
        listen: false,
      );
      await authProvider.initialize();
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('admin-dashboard-screen')),
        findsOneWidget,
      );
      expect(find.text('Wilayah Tugas: 510806'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -700));
      await tester.pumpAndSettle();

      expect(find.text('Gangguan di Buleleng'), findsOneWidget);
      expect(find.text('Laporan Wilayah Lain'), findsNothing);
      expect(find.text('Notifikasi Laporan Baru (1)'), findsOneWidget);
      expect(dashboardRepository.adminCalls, 1);
    });

    testWidgets('Admin report list opens report detail', (tester) async {
      final reportRepository = FakeAdminReportRepository(
        reports: [
          AdminReportView(
            id: 'admin-report-1',
            reportNumber: 'BR-20261217-0001',
            reporterName: 'Pelapor Contoh',
            title: 'Gangguan di Buleleng',
            category: 'Keributan',
            description: 'Kronologi laporan yang perlu ditindaklanjuti.',
            status: 'Menunggu Verifikasi',
            createdAt: DateTime.utc(2026, 12, 17, 7),
            latitude: -8.112,
            longitude: 115.089,
            locationName: 'Buleleng',
            regionId: '510806',
          ),
        ],
      );

      await _pumpApp(
        tester,
        initialSession: const AppSession(role: AppRole.admin),
        initialLocation: AppRoutes.adminReports,
        adminReportRepository: reportRepository,
      );

      expect(find.byKey(const ValueKey('admin-reports-list')), findsOneWidget);
      expect(find.text('Gangguan di Buleleng'), findsOneWidget);
      expect(find.text('Pelapor: Pelapor Contoh'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('admin-report-admin-report-1')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('admin-report-detail')), findsOneWidget);
      expect(
        find.text('Kronologi laporan yang perlu ditindaklanjuti.'),
        findsOneWidget,
      );
      expect(find.text('Pelapor Contoh'), findsOneWidget);
      expect(find.text('Buleleng'), findsOneWidget);
    });

    testWidgets('session changes refresh the protected route', (tester) async {
      await _pumpApp(tester);
      final sessionProvider = _sessionProvider(tester);

      sessionProvider.setSession(const AppSession(role: AppRole.admin));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('admin-dashboard-uninitialized')),
        findsOneWidget,
      );

      sessionProvider.setSession(null);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
    });

    testWidgets('User is redirected away from Admin routes', (tester) async {
      await _pumpApp(
        tester,
        initialSession: const AppSession(role: AppRole.user),
        initialLocation: AppRoutes.adminReports,
      );

      expect(
        find.byKey(const ValueKey('user-dashboard-uninitialized')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('page-title-Data Laporan')),
        findsNothing,
      );
    });

    testWidgets('Admin is redirected away from User routes', (tester) async {
      await _pumpApp(
        tester,
        initialSession: const AppSession(role: AppRole.admin),
        initialLocation: AppRoutes.userReports,
      );

      expect(
        find.byKey(const ValueKey('admin-dashboard-uninitialized')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('page-title-Laporan')), findsNothing);
    });

    testWidgets('role navigation fits common Android screen sizes', (
      tester,
    ) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final size in [
        const Size(320, 720),
        const Size(360, 800),
        const Size(800, 360),
      ]) {
        for (final role in AppRole.values) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          final initialLocation = switch (role) {
            AppRole.user => AppRoutes.userHome,
            AppRole.admin => AppRoutes.adminDashboard,
          };

          await tester.pumpWidget(
            BhabinRadarApp.forTesting(
              initialSession: AppSession(role: role),
              initialLocation: initialLocation,
              authRepository: FakeAuthRepository(),
              dashboardRepository: FakeDashboardRepository(),
              userReportRepository: _RouterUserReportRepository(),
              notificationRepository: _RouterNotificationRepository(),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            tester.takeException(),
            isNull,
            reason: '$role viewport $size',
          );
        }
      }
    });
  });
}

Future<void> _pumpApp(
  WidgetTester tester, {
  AppSession? initialSession,
  String initialLocation = AppRoutes.login,
  DashboardRepository? dashboardRepository,
  ProfileRepository? profileRepository,
  AuthRepository? authRepository,
  AdminReportRepository? adminReportRepository,
}) async {
  await tester.pumpWidget(
    BhabinRadarApp.forTesting(
      initialSession: initialSession,
      initialLocation: initialLocation,
      authRepository: authRepository ?? FakeAuthRepository(),
      dashboardRepository: dashboardRepository ?? FakeDashboardRepository(),
      userReportRepository: _RouterUserReportRepository(),
      notificationRepository: _RouterNotificationRepository(),
      profileRepository: profileRepository ?? _RouterProfileRepository(),
      adminReportRepository: adminReportRepository,
    ),
  );
  await tester.pumpAndSettle();
}

SessionProvider _sessionProvider(WidgetTester tester) {
  final context = tester.element(find.byType(MaterialApp));
  return Provider.of<SessionProvider>(context, listen: false);
}
