import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:bhabin_radar/features/auth/models/profile.dart';
import 'package:bhabin_radar/features/dashboards/data/dashboard_repository.dart';
import 'package:bhabin_radar/features/dashboards/models/dashboard_summary.dart';
import 'package:bhabin_radar/features/dashboards/presentation/providers/admin_dashboard_provider.dart';
import 'package:bhabin_radar/features/dashboards/presentation/providers/user_dashboard_provider.dart';
import 'fake_dashboard_repository.dart';

void main() {
  const userProfile = Profile(
    id: 'user-1',
    fullName: 'Budi Santoso',
    email: 'budi@example.com',
    phone: '+628123456789',
    role: ProfileRole.user,
    photoUrl: null,
    regionId: null,
  );

  const adminProfile = Profile(
    id: 'admin-1',
    fullName: 'Bhabin Buleleng',
    email: 'bhabin@example.com',
    phone: '+628111222333',
    role: ProfileRole.admin,
    photoUrl: null,
    regionId: '510806',
  );

  final sampleReports = [
    DashboardReportItem(
      id: 'rep-1',
      reportNumber: 'BR-20261216-0001',
      title: 'Gangguan Malam Hari',
      category: 'Keributan',
      status: DashboardReportStatus.menungguVerifikasi,
      createdAt: DateTime.utc(2026, 12, 16, 1),
      reporterId: 'user-1',
      regionId: '510806',
    ),
    DashboardReportItem(
      id: 'rep-2',
      reportNumber: 'BR-20261216-0002',
      title: 'Pencurian Sepeda',
      category: 'Pencurian',
      status: DashboardReportStatus.sedangDiproses,
      createdAt: DateTime.utc(2026, 12, 16, 2),
      reporterId: 'user-1',
      regionId: '510806',
    ),
    DashboardReportItem(
      id: 'rep-3',
      reportNumber: 'BR-20261216-0003',
      title: 'Pohon Tumbang',
      category: 'Bencana',
      status: DashboardReportStatus.selesai,
      createdAt: DateTime.utc(2026, 12, 16, 3),
      reporterId: 'user-2',
      regionId: '510806',
    ),
    DashboardReportItem(
      id: 'rep-4',
      reportNumber: 'BR-20261216-0004',
      title: 'Wilayah Lain',
      category: 'Lainnya',
      status: DashboardReportStatus.menungguVerifikasi,
      createdAt: DateTime.utc(2026, 12, 16, 4),
      reporterId: 'user-2',
      regionId: '510801',
    ),
  ];

  group('UserDashboardProvider', () {
    test('transitions loading -> data and scopes to user reports', () async {
      final completer = Completer<void>();
      final repository = FakeDashboardRepository(
        reports: sampleReports,
        completer: completer,
      );
      final provider = UserDashboardProvider(repository: repository);
      addTearDown(provider.dispose);

      final future = provider.load(userProfile);
      expect(provider.isLoading, isTrue);

      completer.complete();
      await future;

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.hasEmptyData, isFalse);
      expect(provider.summary?.fullName, 'Budi Santoso');
      expect(provider.summary?.totalReports, 2);
      expect(provider.summary?.pendingCount, 1);
      expect(provider.summary?.beingProcessedCount, 1);
    });

    test('sets empty state when user has no reports', () async {
      final provider = UserDashboardProvider(
        repository: FakeDashboardRepository(reports: [sampleReports[2]]),
      );
      addTearDown(provider.dispose);

      await provider.load(userProfile);

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.hasEmptyData, isTrue);
      expect(provider.summary?.totalReports, 0);
    });

    test(
      'surfaces explicit error instead of empty state and allows retry',
      () async {
        final repository = FakeDashboardRepository(
          reports: sampleReports,
          userFailure: const DashboardFailure('Koneksi gagal'),
        );
        final provider = UserDashboardProvider(repository: repository);
        addTearDown(provider.dispose);

        await provider.load(userProfile);

        expect(provider.isLoading, isFalse);
        expect(provider.errorMessage, 'Koneksi gagal');
        expect(provider.summary, isNull);
        expect(provider.hasEmptyData, isFalse);

        repository.userFailure = null;
        await provider.load(userProfile);

        expect(provider.errorMessage, isNull);
        expect(provider.summary?.totalReports, 2);
      },
    );
  });

  group('AdminDashboardProvider', () {
    test(
      'loads only reports in Admin region and unread notifications',
      () async {
        final notifications = [
          DashboardNotificationItem(
            id: 'notif-1',
            reportId: 'rep-1',
            title: 'Laporan Baru Masuk',
            message: 'Gangguan Malam Hari perlu verifikasi.',
            isRead: false,
            createdAt: DateTime.utc(2026, 12, 16, 5),
          ),
        ];
        final provider = AdminDashboardProvider(
          repository: FakeDashboardRepository(
            reports: sampleReports,
            notifications: notifications,
          ),
        );
        addTearDown(provider.dispose);

        await provider.load(adminProfile);

        expect(provider.isLoading, isFalse);
        expect(provider.errorMessage, isNull);
        expect(provider.summary?.regionId, '510806');
        expect(provider.summary?.totalReports, 3);
        expect(provider.summary?.newReportsCount, 1);
        expect(provider.summary?.inProgressCount, 1);
        expect(provider.summary?.completedCount, 1);
        expect(provider.summary?.unreadNotificationCount, 1);
      },
    );

    test('rejects User profile on AdminDashboardProvider', () async {
      final provider = AdminDashboardProvider(
        repository: FakeDashboardRepository(reports: sampleReports),
      );
      addTearDown(provider.dispose);

      await provider.load(userProfile);

      expect(provider.summary, isNull);
      expect(provider.errorMessage, contains('petugas'));
    });

    test('sets empty state when region has zero reports', () async {
      final provider = AdminDashboardProvider(
        repository: FakeDashboardRepository(reports: [sampleReports[3]]),
      );
      addTearDown(provider.dispose);

      await provider.load(adminProfile);

      expect(provider.errorMessage, isNull);
      expect(provider.hasEmptyData, isTrue);
      expect(provider.summary?.totalReports, 0);
    });
  });
}
