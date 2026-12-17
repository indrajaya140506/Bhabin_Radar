import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:bhabin_radar/features/reports/data/report_follow_up_repository.dart';
import 'package:bhabin_radar/features/reports/presentation/providers/report_follow_up_provider.dart';

class _FakeReportFollowUpRepository implements ReportFollowUpRepository {
  int saveCalls = 0;
  Completer<void>? saveCompleter;
  ReportFollowUpFailure? failure;
  String? savedReportId;
  String? savedStatus;
  String? savedNotes;

  @override
  Future<void> saveFollowUp({
    required String reportId,
    required String status,
    required String? notes,
  }) async {
    saveCalls++;
    savedReportId = reportId;
    savedStatus = status;
    savedNotes = notes;
    if (failure case final value?) {
      throw value;
    }
    await saveCompleter?.future;
  }
}

void main() {
  group('ReportFollowUpProvider', () {
    test('requires a rejection reason and caps it at 500 characters', () async {
      final repository = _FakeReportFollowUpRepository();
      final provider = ReportFollowUpProvider(repository: repository);

      expect(
        await provider.submit(
          reportId: 'report-1',
          status: 'Ditolak',
          notes: '  ',
        ),
        isFalse,
      );
      expect(
        provider.errorMessage,
        'Alasan penolakan wajib diisi dan maksimal 500 karakter.',
      );

      expect(
        await provider.submit(
          reportId: 'report-1',
          status: 'Ditolak',
          notes: List.filled(501, 'x').join(),
        ),
        isFalse,
      );
      expect(repository.saveCalls, 0);
    });

    test('submits once and trims notes while a save is in progress', () async {
      final repository = _FakeReportFollowUpRepository()
        ..saveCompleter = Completer<void>();
      final provider = ReportFollowUpProvider(repository: repository);

      final firstSubmission = provider.submit(
        reportId: 'report-1',
        status: 'Dalam Penanganan',
        notes: '  Tindak lanjut dilakukan.  ',
      );
      expect(provider.isSubmitting, isTrue);
      expect(
        await provider.submit(
          reportId: 'report-1',
          status: 'Selesai',
          notes: 'Duplikat',
        ),
        isFalse,
      );
      expect(repository.saveCalls, 1);
      expect(repository.savedReportId, 'report-1');
      expect(repository.savedStatus, 'Dalam Penanganan');
      expect(repository.savedNotes, 'Tindak lanjut dilakukan.');

      repository.saveCompleter!.complete();
      expect(await firstSubmission, isTrue);
      expect(provider.isSubmitting, isFalse);
    });

    test('surfaces repository failures without a success result', () async {
      final repository = _FakeReportFollowUpRepository()
        ..failure = const ReportFollowUpFailure('Tidak dapat menyimpan.');
      final provider = ReportFollowUpProvider(repository: repository);

      expect(
        await provider.submit(
          reportId: 'report-1',
          status: 'Selesai',
          notes: 'Selesai.',
        ),
        isFalse,
      );
      expect(provider.errorMessage, 'Tidak dapat menyimpan.');
      expect(provider.isSubmitting, isFalse);
    });
  });
}
