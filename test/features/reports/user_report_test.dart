import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bhabin_radar/features/reports/data/user_report_repository.dart';
import 'package:bhabin_radar/features/reports/presentation/providers/user_report_provider.dart';
import 'package:bhabin_radar/features/reports/presentation/screens/report_history_screen.dart';
import 'package:bhabin_radar/features/reports/presentation/screens/user_report_detail_screen.dart';

class FakeUserReportRepository implements UserReportRepository {
  FakeUserReportRepository({
    required this.currentUserId,
    required List<UserReportDetail> allReports,
    this.historyFailure,
    this.detailFailure,
    this.mediaFailure,
  }) : _allReports = allReports;

  final String currentUserId;
  final List<UserReportDetail> _allReports;
  UserReportFailure? historyFailure;
  UserReportFailure? detailFailure;
  UserReportFailure? mediaFailure;

  @override
  Future<List<UserReportSummary>> fetchUserReports() async {
    if (historyFailure case final failure?) {
      throw failure;
    }
    return _allReports
        .where((report) => report.reporterId == currentUserId)
        .map(
          (report) => UserReportSummary(
            id: report.id,
            reportNumber: report.reportNumber,
            reporterId: report.reporterId,
            title: report.title,
            category: report.category,
            status: report.status,
            createdAt: report.createdAt,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<UserReportDetail> fetchUserReportDetail(String reportId) async {
    if (detailFailure case final failure?) {
      throw failure;
    }
    final match = _allReports.where(
      (report) => report.id == reportId && report.reporterId == currentUserId,
    );
    if (match.isEmpty) {
      throw const UserReportFailure(
        'Laporan tidak ditemukan atau Anda tidak memiliki akses.',
      );
    }
    return match.first;
  }

  @override
  Future<String?> createSignedMediaUrl(String storagePath) async {
    if (mediaFailure case final failure?) {
      throw failure;
    }
    if (storagePath.trim().isEmpty) {
      return null;
    }
    return 'https://signed.example.test/$storagePath';
  }
}

List<UserReportDetail> _sampleReports() {
  final created = DateTime.utc(2026, 12, 15, 2, 30);
  return [
    UserReportDetail(
      id: 'rep-1',
      reportNumber: 'BR-20261215-0001',
      reporterId: 'user-1',
      title: 'Pencurian Motor di Parkiran',
      category: 'Pencurian',
      description: 'Kendaraan hilang saat diparkir di depan minimarket.',
      imageUrl: 'reports/rep-1/photo.jpg',
      latitude: -8.650000,
      longitude: 115.216667,
      locationName: 'Denpasar Timur',
      status: 'Sedang Diproses',
      createdAt: created,
      updatedAt: created.add(const Duration(hours: 1)),
      followUps: [
        UserReportFollowUp(
          id: 'upd-1',
          reportId: 'rep-1',
          status: 'Sedang Diproses',
          notes: 'Petugas menuju lokasi untuk olah TKP.',
          evidenceUrl: 'updates/rep-1/evidence.jpg',
          createdAt: created.add(const Duration(minutes: 45)),
        ),
      ],
    ),
    UserReportDetail(
      id: 'rep-2',
      reportNumber: 'BR-20261215-0002',
      reporterId: 'user-2',
      title: 'Laporan Milik User Lain',
      category: 'Keributan',
      description: 'Laporan ini tidak boleh diakses oleh user-1.',
      imageUrl: 'reports/rep-2/photo.jpg',
      latitude: -8.670000,
      longitude: 115.220000,
      locationName: 'Denpasar Selatan',
      status: 'Menunggu Verifikasi',
      createdAt: created,
      updatedAt: created,
      followUps: const [],
    ),
  ];
}

void main() {
  group('UserReportProvider & cross-owner isolation', () {
    test('returns only reports belonging to current user', () async {
      final repo = FakeUserReportRepository(
        currentUserId: 'user-1',
        allReports: _sampleReports(),
      );
      final provider = UserReportProvider(repository: repo);

      await provider.loadHistory();

      expect(provider.historyErrorMessage, isNull);
      expect(provider.reports.length, 1);
      expect(provider.reports.first.id, 'rep-1');
      expect(provider.reports.first.reportNumber, 'BR-20261215-0001');
    });

    test('denies cross-owner detail access for another user report', () async {
      final repo = FakeUserReportRepository(
        currentUserId: 'user-1',
        allReports: _sampleReports(),
      );
      final provider = UserReportProvider(repository: repo);

      await provider.loadReportDetail('rep-2');

      expect(provider.selectedReport, isNull);
      expect(
        provider.detailErrorMessage,
        'Laporan tidak ditemukan atau Anda tidak memiliki akses.',
      );
    });

    test(
      'resolves authorized private media URLs and handles media errors explicitly',
      () async {
        final repo = FakeUserReportRepository(
          currentUserId: 'user-1',
          allReports: _sampleReports(),
        );
        final provider = UserReportProvider(repository: repo);

        await provider.loadReportDetail('rep-1');

        expect(provider.selectedReport?.id, 'rep-1');
        expect(
          provider.signedReportPhotoUrl,
          'https://signed.example.test/reports/rep-1/photo.jpg',
        );
        expect(
          provider.signedEvidenceUrls['upd-1'],
          'https://signed.example.test/updates/rep-1/evidence.jpg',
        );

        repo.mediaFailure = const UserReportFailure('Media tidak diotorisasi');
        await provider.loadReportDetail('rep-1');

        expect(provider.selectedReport?.id, 'rep-1');
        expect(provider.reportPhotoErrorMessage, 'Media tidak diotorisasi');
        expect(
          provider.evidenceErrorMessages['upd-1'],
          'Media tidak diotorisasi',
        );
      },
    );
  });

  group('User report history & detail screens', () {
    testWidgets(
      'shows empty, error+retry, and navigates from history to detail',
      (tester) async {
        final repo = FakeUserReportRepository(
          currentUserId: 'user-1',
          allReports: const [],
          historyFailure: const UserReportFailure('Gagal memuat riwayat'),
        );
        final provider = UserReportProvider(repository: repo);

        await tester.pumpWidget(
          ChangeNotifierProvider<UserReportProvider>.value(
            value: provider,
            child: const MaterialApp(home: ReportHistoryScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('report-history-error')),
          findsOneWidget,
        );
        expect(find.text('Gagal memuat riwayat'), findsOneWidget);

        repo.historyFailure = null;
        await tester.tap(find.byKey(const ValueKey('report-history-retry')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('report-history-empty')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'displays report summary and navigates to full detail without edit/delete',
      (tester) async {
        final repo = FakeUserReportRepository(
          currentUserId: 'user-1',
          allReports: _sampleReports(),
          mediaFailure: const UserReportFailure('Signed URL gagal'),
        );
        final provider = UserReportProvider(repository: repo);

        await tester.pumpWidget(
          ChangeNotifierProvider<UserReportProvider>.value(
            value: provider,
            child: const MaterialApp(home: ReportHistoryScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('BR-20261215-0001'), findsOneWidget);
        expect(find.text('Pencurian Motor di Parkiran'), findsOneWidget);
        expect(find.text('Pencurian'), findsOneWidget);
        expect(find.text('Sedang Diproses'), findsOneWidget);
        expect(find.text('Laporan Milik User Lain'), findsNothing);
        expect(find.byIcon(Icons.delete), findsNothing);
        expect(find.byIcon(Icons.edit), findsNothing);

        await tester.tap(
          find.byKey(const ValueKey('report-history-item-rep-1')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(UserReportDetailScreen), findsOneWidget);
        expect(find.text('BR-20261215-0001'), findsOneWidget);
        expect(
          find.text('Kendaraan hilang saat diparkir di depan minimarket.'),
          findsOneWidget,
        );
        expect(find.text('Denpasar Timur'), findsOneWidget);
        expect(find.textContaining('-8.650000, 115.216667'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('report-detail-photo-error')),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.text('Petugas menuju lokasi untuk olah TKP.'),
          200,
        );
        expect(
          find.text('Petugas menuju lokasi untuk olah TKP.'),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('report-followup-photo-error-upd-1')),
          200,
        );
        expect(
          find.byKey(const ValueKey('report-followup-photo-error-upd-1')),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.delete), findsNothing);
        expect(find.byIcon(Icons.edit), findsNothing);
      },
    );
  });
}
