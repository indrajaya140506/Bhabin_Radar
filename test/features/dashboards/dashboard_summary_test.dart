import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bhabin_radar/features/auth/models/profile.dart';
import 'package:bhabin_radar/features/dashboards/data/dashboard_repository.dart';
import 'package:bhabin_radar/features/dashboards/models/dashboard_summary.dart';

void main() {
  group('DashboardReportStatus', () {
    test('parses statuses from the active database constraint', () {
      expect(
        DashboardReportStatus.fromRaw('Menunggu Verifikasi'),
        DashboardReportStatus.menungguVerifikasi,
      );
      expect(
        DashboardReportStatus.fromRaw('Sedang Diproses'),
        DashboardReportStatus.sedangDiproses,
      );
      expect(
        DashboardReportStatus.fromRaw('Dalam Penanganan'),
        DashboardReportStatus.dalamPenanganan,
      );
      expect(
        DashboardReportStatus.fromRaw('Selesai'),
        DashboardReportStatus.selesai,
      );
      expect(
        DashboardReportStatus.fromRaw('Ditolak'),
        DashboardReportStatus.ditolak,
      );
    });

    test('throws FormatException on unknown status', () {
      expect(
        () => DashboardReportStatus.fromRaw('Tidak Sah'),
        throwsFormatException,
      );
      expect(
        () => DashboardReportStatus.fromRaw('Diverifikasi'),
        throwsFormatException,
      );
      expect(
        () => DashboardReportStatus.fromRaw('Diproses'),
        throwsFormatException,
      );
    });
  });

  group('Dashboard summary isolation', () {
    final reports = [
      DashboardReportItem(
        id: 'r1',
        reportNumber: 'BR-20261216-0001',
        title: 'Laporan User A wilayah 510801',
        category: 'Pencurian',
        status: DashboardReportStatus.menungguVerifikasi,
        createdAt: DateTime.utc(2026, 12, 16, 1),
        reporterId: 'user-a',
        regionId: '510801',
      ),
      DashboardReportItem(
        id: 'r2',
        reportNumber: 'BR-20261216-0002',
        title: 'Laporan User B wilayah 510801',
        category: 'Kecelakaan',
        status: DashboardReportStatus.dalamPenanganan,
        createdAt: DateTime.utc(2026, 12, 16, 2),
        reporterId: 'user-b',
        regionId: '510801',
      ),
      DashboardReportItem(
        id: 'r3',
        reportNumber: 'BR-20261216-0003',
        title: 'Laporan User A wilayah 510802',
        category: 'Bencana',
        status: DashboardReportStatus.selesai,
        createdAt: DateTime.utc(2026, 12, 16, 3),
        reporterId: 'user-a',
        regionId: '510802',
      ),
    ];

    test('UserDashboardSummary only includes reports owned by userId', () {
      final summary = UserDashboardSummary.fromReports(
        userId: 'user-a',
        fullName: 'User A',
        reports: reports,
      );

      expect(summary.totalReports, 2);
      expect(summary.pendingCount, 1);
      expect(summary.completedCount, 1);
      expect(summary.beingProcessedCount, 0);
      expect(summary.beingHandledCount, 0);
      expect(
        summary.recentReports.every((item) => item.reporterId == 'user-a'),
        isTrue,
      );
      expect(summary.recentReports.first.id, 'r3');
    });

    test('AdminDashboardSummary only includes reports in Admin regionId', () {
      final notifications = [
        DashboardNotificationItem(
          id: 'n1',
          reportId: 'r1',
          title: 'Laporan Baru 1',
          message: 'Masuk di wilayah 510801',
          isRead: false,
          createdAt: DateTime.utc(2026, 12, 16, 4),
        ),
        DashboardNotificationItem(
          id: 'n2',
          reportId: 'r2',
          title: 'Sudah Dibaca',
          message: 'Notifikasi lama',
          isRead: true,
          createdAt: DateTime.utc(2026, 12, 16, 3),
        ),
      ];

      final summary = AdminDashboardSummary.fromData(
        regionId: '510801',
        reports: reports,
        notifications: notifications,
      );

      expect(summary.totalReports, 2);
      expect(summary.newReportsCount, 1);
      expect(summary.inProgressCount, 1);
      expect(summary.completedCount, 0);
      expect(
        summary.recentReports.every((item) => item.regionId == '510801'),
        isTrue,
      );
      expect(summary.unreadNotificationCount, 1);
      expect(summary.unreadNotifications.single.id, 'n1');
    });
  });

  group('SupabaseDashboardRepository validation guards', () {
    final repository = SupabaseDashboardRepository(
      SupabaseClient('https://example.supabase.co', 'anon-key-placeholder'),
    );

    test('rejects Admin profile when calling fetchUserSummary', () async {
      const admin = Profile(
        id: 'admin-1',
        fullName: 'Petugas',
        email: 'admin@example.com',
        phone: null,
        role: ProfileRole.admin,
        photoUrl: null,
        regionId: '510801',
      );

      await expectLater(
        repository.fetchUserSummary(profile: admin),
        throwsA(isA<DashboardFailure>()),
      );
    });

    test(
      'rejects User profile or Admin without regionId on fetchAdminSummary',
      () async {
        const user = Profile(
          id: 'user-1',
          fullName: 'Warga',
          email: 'user@example.com',
          phone: null,
          role: ProfileRole.user,
          photoUrl: null,
          regionId: null,
        );
        const adminWithoutRegion = Profile(
          id: 'admin-2',
          fullName: 'Petugas',
          email: 'admin2@example.com',
          phone: null,
          role: ProfileRole.admin,
          photoUrl: null,
          regionId: '   ',
        );

        await expectLater(
          repository.fetchAdminSummary(profile: user),
          throwsA(isA<DashboardFailure>()),
        );
        await expectLater(
          repository.fetchAdminSummary(profile: adminWithoutRegion),
          throwsA(isA<DashboardFailure>()),
        );
      },
    );
  });
}
