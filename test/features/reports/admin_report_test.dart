import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bhabin_radar/features/reports/data/admin_report_repository.dart';
import 'package:bhabin_radar/features/reports/presentation/providers/admin_report_provider.dart';
import 'package:bhabin_radar/features/reports/presentation/screens/admin_report_detail_screen.dart';
import 'package:bhabin_radar/features/reports/presentation/screens/admin_report_list_screen.dart';
import '../../support/fake_admin_report_repository.dart';

void main() {
  group('AdminReportView', () {
    test('maps only fields needed by the Admin screens', () {
      final report = AdminReportView.fromJson({
        'id': 'report-1',
        'report_number': 'BR-20261217-0001',
        'title': 'Laporan contoh',
        'category': 'Pencurian',
        'description': 'Kronologi contoh laporan yang cukup panjang.',
        'status': 'Menunggu Verifikasi',
        'created_at': '2026-12-17T00:00:00Z',
        'latitude': 1.234,
        'longitude': -8.456,
        'location_name': 'Denpasar',
        'region_id': '5171010',
        'reporter': {'full_name': 'Pelapor Contoh'},
      });

      expect(report.reporterName, 'Pelapor Contoh');
      expect(report.regionId, '5171010');
      expect(report.latitude, 1.234);
    });

    test('rejects malformed detail data', () {
      expect(
        () => AdminReportView.fromJson({
          'reporter': {'full_name': 'Pelapor'},
        }),
        throwsFormatException,
      );
    });
  });

  group('AdminReportProvider', () {
    test('loads list and detail from the repository', () async {
      final provider = AdminReportProvider(
        repository: FakeAdminReportRepository(reports: [_report]),
      );

      await provider.loadReports();
      expect(provider.reports, [_report]);
      expect(provider.listErrorMessage, isNull);

      await provider.loadReport(_report.id);
      expect(provider.selectedReport, _report);
      expect(provider.detailErrorMessage, isNull);
    });

    test(
      'exposes repository failures instead of treating them as empty',
      () async {
        final provider = AdminReportProvider(
          repository: FakeAdminReportRepository(
            failure: const AdminReportFailure('Data laporan gagal dimuat.'),
          ),
        );

        await provider.loadReports();

        expect(provider.reports, isEmpty);
        expect(provider.listErrorMessage, 'Data laporan gagal dimuat.');
        expect(provider.isListLoading, isFalse);
      },
    );

    test('exposes private photo authorization failures', () async {
      final provider = AdminReportProvider(
        repository: FakeAdminReportRepository(
          reports: [_report],
          photoFailure: const AdminReportFailure(
            'Akses Storage ditolak. Periksa kebijakan media privat.',
          ),
        ),
      );

      await provider.loadReport(_report.id);

      expect(provider.reportPhotos, isEmpty);
      expect(
        provider.photoErrorMessage,
        'Akses Storage ditolak. Periksa kebijakan media privat.',
      );
    });
  });

  group('Admin report screens', () {
    testWidgets('list shows required report fields and opens detail', (
      tester,
    ) async {
      String? openedReportId;
      final provider = AdminReportProvider(
        repository: FakeAdminReportRepository(reports: [_report]),
      );
      await tester.pumpWidget(
        _app(
          provider,
          AdminReportListScreen(
            onOpenDetail: (reportId) => openedReportId = reportId,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BR-20261217-0001'), findsOneWidget);
      expect(find.text('Pelapor: Pelapor Contoh'), findsOneWidget);
      expect(find.text('Kategori: Pencurian'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('report-status-Menunggu Verifikasi')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('admin-report-report-1')));
      await tester.pumpAndSettle();
      expect(openedReportId, 'report-1');
    });

    testWidgets('list renders empty and error states distinctly', (
      tester,
    ) async {
      final emptyProvider = AdminReportProvider(
        repository: FakeAdminReportRepository(),
      );
      await tester.pumpWidget(
        _app(emptyProvider, const AdminReportListScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('admin-reports-empty')), findsOneWidget);

      final failedProvider = AdminReportProvider(
        repository: FakeAdminReportRepository(
          failure: const AdminReportFailure('Akses laporan ditolak.'),
        ),
      );
      await tester.pumpWidget(
        _app(
          failedProvider,
          const AdminReportListScreen(key: ValueKey('failed-reports-screen')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('admin-reports-error')), findsOneWidget);
      expect(find.text('Akses laporan ditolak.'), findsOneWidget);
    });

    testWidgets(
      'detail renders location, empty photo state, and follow-up action',
      (tester) async {
        String? openedReportId;
        final provider = AdminReportProvider(
          repository: FakeAdminReportRepository(reports: [_report]),
        );
        await tester.pumpWidget(
          _app(
            provider,
            AdminReportDetailScreen(
              reportId: 'report-1',
              onOpenFollowUp: (reportId) => openedReportId = reportId,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('admin-report-detail')),
          findsOneWidget,
        );
        expect(
          find.text('Kronologi contoh laporan yang cukup panjang.'),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('admin-report-coordinates')),
          300,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.text('1.234, -8.456'), findsOneWidget);
        expect(find.text('Denpasar'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('admin-report-photos-empty')),
          300,
          scrollable: find.byType(Scrollable).last,
        );
        expect(
          find.byKey(const ValueKey('admin-report-photos-empty')),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('admin-report-follow-up')),
          300,
          scrollable: find.byType(Scrollable).last,
        );
        final followUpButton = tester.widget<FilledButton>(
          find.byKey(const ValueKey('admin-report-follow-up')),
        );
        expect(followUpButton.onPressed, isNotNull);
        await tester.tap(find.byKey(const ValueKey('admin-report-follow-up')));
        expect(openedReportId, 'report-1');
      },
    );
  });
}

Widget _app(AdminReportProvider provider, Widget screen) {
  return ChangeNotifierProvider<AdminReportProvider>.value(
    value: provider,
    child: MaterialApp(home: Scaffold(body: screen)),
  );
}

final _report = AdminReportView(
  id: 'report-1',
  reportNumber: 'BR-20261217-0001',
  reporterName: 'Pelapor Contoh',
  title: 'Laporan contoh',
  category: 'Pencurian',
  description: 'Kronologi contoh laporan yang cukup panjang.',
  status: 'Menunggu Verifikasi',
  createdAt: DateTime.utc(2026, 12, 17),
  latitude: 1.234,
  longitude: -8.456,
  locationName: 'Denpasar',
  regionId: '5171010',
);
