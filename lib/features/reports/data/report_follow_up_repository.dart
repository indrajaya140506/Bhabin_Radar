import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReportFollowUpFailure implements Exception {
  const ReportFollowUpFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class ReportFollowUpRepository {
  Future<void> saveFollowUp({
    required String reportId,
    required String status,
    required String? notes,
  });
}

class SupabaseReportFollowUpRepository implements ReportFollowUpRepository {
  SupabaseReportFollowUpRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> saveFollowUp({
    required String reportId,
    required String status,
    required String? notes,
  }) async {
    if (_client.auth.currentUser == null) {
      throw const ReportFollowUpFailure(
        'Sesi tidak aktif. Silakan login kembali.',
      );
    }

    try {
      await _client.rpc(
        'admin_update_report_with_follow_up',
        params: {'p_report_id': reportId, 'p_status': status, 'p_notes': notes},
      );
    } on PostgrestException catch (error) {
      debugPrint('[AdminReportFollowUp] PostgREST error code=${error.code}');
      throw ReportFollowUpFailure(_postgrestMessage(error.code));
    } on AuthException {
      throw const ReportFollowUpFailure(
        'Sesi tidak valid. Silakan login kembali.',
      );
    } on SocketException {
      throw const ReportFollowUpFailure(
        'Tidak dapat terhubung ke server. Periksa koneksi lalu coba lagi.',
      );
    }
  }

  String _postgrestMessage(String? code) {
    return switch (code) {
      '42501' =>
        'Anda tidak memiliki izin untuk menindaklanjuti laporan ini atau laporan berada di luar wilayah tugas.',
      'P0001' => 'Perubahan laporan ditolak oleh trigger keamanan database.',
      '22023' ||
      '23514' => 'Status atau catatan tindak lanjut tidak memenuhi aturan.',
      _ =>
        'Tindak lanjut gagal disimpan. Periksa koneksi dan hak akses, lalu coba lagi.',
    };
  }
}
