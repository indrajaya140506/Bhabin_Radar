import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bhabin_radar/app/theme/app_theme.dart';
import 'package:bhabin_radar/features/auth/models/profile.dart';
import 'package:bhabin_radar/features/dashboards/data/dashboard_repository.dart';
import 'package:bhabin_radar/features/dashboards/models/dashboard_summary.dart';
import 'package:bhabin_radar/features/dashboards/presentation/providers/admin_dashboard_provider.dart';
import 'package:bhabin_radar/features/dashboards/presentation/providers/user_dashboard_provider.dart';
import 'package:bhabin_radar/features/dashboards/presentation/screens/admin_dashboard_screen.dart';
import 'package:bhabin_radar/features/dashboards/presentation/screens/user_dashboard_screen.dart';
import 'fake_dashboard_repository.dart';

void main() {
  const userProfile = Profile(
    id: 'user-1',
    fullName: 'Siti Rahayu',
    email: 'siti@example.com',
    phone: '+628123456789',
    role: ProfileRole.user,
    photoUrl: null,
    regionId: null,
  );

  const adminProfile = Profile(
    id: 'admin-1',
    fullName: 'Aiptu Made',
    email: 'made@example.com',
    phone: '+628111222333',
    role: ProfileRole.admin,
    photoUrl: null,
    regionId: '510806',
  );

  final sampleReports = [
    DashboardReportItem(
      id: 'r-user',
      reportNumber: 'BR-20261216-0001',
      title: 'Lampu Jalan Padam',
      category: 'Gangguan ketertiban',
      status: DashboardReportStatus.menungguVerifikasi,
      createdAt: DateTime.utc(2026, 12, 16, 2),
      reporterId: 'user-1',
      regionId: '510806',
    ),
    DashboardReportItem(
      id: 'r-other-user',
      reportNumber: 'BR-20261216-0002',
      title: 'Laporan Orang Lain',
      category: 'Pencurian',
      status: DashboardReportStatus.dalamPenanganan,
      createdAt: DateTime.utc(2026, 12, 16, 3),
      reporterId: 'user-2',
      regionId: '510806',
    ),
    DashboardReportItem(
      id: 'r-other-region',
      reportNumber: 'BR-20261216-0003',
      title: 'Laporan Wilayah Lain',
      category: 'Bencana',
      status: DashboardReportStatus.selesai,
      createdAt: DateTime.utc(2026, 12, 16, 4),
      reporterId: 'user-2',
      regionId: '510809',
    ),
  ];

  group('UserDashboardScreen', () {
    testWidgets(
      'shows loading, then greeting, CTA, counts, and recent report',
      (tester) async {
        final completer = Completer<void>();
        final repository = FakeDashboardRepository(
          reports: sampleReports,
          completer: completer,
        );
        final provider = UserDashboardProvider(repository: repository);
        var createTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: ChangeNotifierProvider<UserDashboardProvider>.value(
              value: provider,
              child: Scaffold(
                body: UserDashboardScreen(
                  profile: userProfile,
                  onCreateReportPressed: () => createTapped = true,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(
          find.byKey(const ValueKey('user-dashboard-loading')),
          findsOneWidget,
        );

        completer.complete();
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('user-dashboard-greeting')),
          findsOneWidget,
        );
        expect(find.text('Halo, Siti Rahayu'), findsOneWidget);
        expect(find.text('Lampu Jalan Padam'), findsOneWidget);
        expect(find.text('Laporan Orang Lain'), findsNothing);
        expect(find.text('Wilayah Tugas: 510806'), findsNothing);

        await tester.tap(
          find.byKey(const ValueKey('user-dashboard-create-report')),
        );
        expect(createTapped, isTrue);
      },
    );

    testWidgets('shows empty state while keeping greeting and CTA', (
      tester,
    ) async {
      final provider = UserDashboardProvider(
        repository: FakeDashboardRepository(reports: const []),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ChangeNotifierProvider<UserDashboardProvider>.value(
            value: provider,
            child: const Scaffold(
              body: UserDashboardScreen(profile: userProfile),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Halo, Siti Rahayu'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('user-dashboard-create-report')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('user-dashboard-empty')),
        findsOneWidget,
      );
    });

    testWidgets('shows error state and retries manually on tap', (
      tester,
    ) async {
      final repository = FakeDashboardRepository(
        reports: sampleReports,
        userFailure: const DashboardFailure('Jaringan terputus.'),
      );
      final provider = UserDashboardProvider(repository: repository);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ChangeNotifierProvider<UserDashboardProvider>.value(
            value: provider,
            child: const Scaffold(
              body: UserDashboardScreen(profile: userProfile),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('user-dashboard-error')),
        findsOneWidget,
      );
      expect(find.text('Jaringan terputus.'), findsOneWidget);

      repository.userFailure = null;
      await tester.tap(find.byKey(const ValueKey('user-dashboard-retry')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('user-dashboard-screen')),
        findsOneWidget,
      );
      expect(find.text('Lampu Jalan Padam'), findsOneWidget);
    });

    testWidgets('renders without overflow on compact Android viewports', (
      tester,
    ) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final size in [const Size(320, 720), const Size(360, 800)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        final repository = FakeDashboardRepository(reports: sampleReports);
        final provider = UserDashboardProvider(repository: repository);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: ChangeNotifierProvider<UserDashboardProvider>.value(
              value: provider,
              child: const Scaffold(
                body: UserDashboardScreen(profile: userProfile),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(provider.isLoading, isFalse);
        expect(repository.userCalls, 1);
        expect(provider.errorMessage, isNull);
        expect(provider.summary?.totalReports, 1);
        expect(tester.takeException(), isNull, reason: 'Viewport $size');
      }
    });
  });

  group('AdminDashboardScreen', () {
    testWidgets(
      'shows region stats, notifications, and scoped recent reports',
      (tester) async {
        final repository = FakeDashboardRepository(
          reports: sampleReports,
          notifications: [
            DashboardNotificationItem(
              id: 'n1',
              reportId: 'r-user',
              title: 'Laporan Baru Wilayah 510806',
              message: 'Lampu Jalan Padam menunggu verifikasi.',
              isRead: false,
              createdAt: DateTime.utc(2026, 12, 16, 5),
            ),
          ],
        );
        final provider = AdminDashboardProvider(repository: repository);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: ChangeNotifierProvider<AdminDashboardProvider>.value(
              value: provider,
              child: const Scaffold(
                body: AdminDashboardScreen(profile: adminProfile),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Wilayah Tugas: 510806'), findsOneWidget);
        expect(find.text('Notifikasi Laporan Baru (1)'), findsOneWidget);
        expect(find.text('Lampu Jalan Padam'), findsOneWidget);
        expect(find.text('Laporan Orang Lain'), findsOneWidget);
        expect(find.text('Laporan Wilayah Lain'), findsNothing);
        expect(
          find.byKey(const ValueKey('user-dashboard-create-report')),
          findsNothing,
        );
      },
    );

    testWidgets('shows empty state when region has no reports', (tester) async {
      final provider = AdminDashboardProvider(
        repository: FakeDashboardRepository(reports: [sampleReports[2]]),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ChangeNotifierProvider<AdminDashboardProvider>.value(
            value: provider,
            child: const Scaffold(
              body: AdminDashboardScreen(profile: adminProfile),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('admin-dashboard-empty')),
        findsOneWidget,
      );
    });

    testWidgets('shows error state and retries manually', (tester) async {
      final repository = FakeDashboardRepository(
        reports: sampleReports,
        adminFailure: const DashboardFailure('Gagal memuat wilayah.'),
      );
      final provider = AdminDashboardProvider(repository: repository);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ChangeNotifierProvider<AdminDashboardProvider>.value(
            value: provider,
            child: const Scaffold(
              body: AdminDashboardScreen(profile: adminProfile),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('admin-dashboard-error')),
        findsOneWidget,
      );
      expect(find.text('Gagal memuat wilayah.'), findsOneWidget);

      repository.adminFailure = null;
      await tester.tap(find.byKey(const ValueKey('admin-dashboard-retry')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('admin-dashboard-screen')),
        findsOneWidget,
      );
    });
  });
}
