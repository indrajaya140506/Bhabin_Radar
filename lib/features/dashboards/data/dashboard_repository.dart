import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/models/profile.dart';
import '../models/dashboard_summary.dart';

/// Explicit error surfaced by dashboard data operations without leaking secrets.
class DashboardFailure implements Exception {
  const DashboardFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class DashboardRepository {
  Future<UserDashboardSummary> fetchUserSummary({required Profile profile});

  Future<AdminDashboardSummary> fetchAdminSummary({required Profile profile});
}

class SupabaseDashboardRepository implements DashboardRepository {
  SupabaseDashboardRepository(this._client);

  final SupabaseClient _client;

  static const _reportColumns =
      'id, report_number, reporter_id, title, category, status, region_id, created_at';
  static const _notificationColumns =
      'id, report_id, title, message, is_read, created_at';

  @override
  Future<UserDashboardSummary> fetchUserSummary({required Profile profile}) {
    if (profile.role != ProfileRole.user) {
      return Future.error(
        const DashboardFailure(
          'Dashboard User hanya tersedia untuk akun masyarakat.',
        ),
      );
    }

    return _execute(() async {
      final rows = await _client
          .from('reports')
          .select(_reportColumns)
          .eq('reporter_id', profile.id)
          .order('created_at', ascending: false);

      final reports = _parseReports(rows);
      return UserDashboardSummary.fromReports(
        userId: profile.id,
        fullName: profile.fullName,
        reports: reports,
      );
    });
  }

  @override
  Future<AdminDashboardSummary> fetchAdminSummary({required Profile profile}) {
    if (profile.role != ProfileRole.admin) {
      return Future.error(
        const DashboardFailure(
          'Dashboard Admin hanya tersedia untuk akun petugas.',
        ),
      );
    }
    final regionId = profile.regionId?.trim();
    if (regionId == null || regionId.isEmpty) {
      return Future.error(
        const DashboardFailure(
          'Wilayah tugas Admin belum ditetapkan. Hubungi pengelola sistem.',
        ),
      );
    }

    return _execute(() async {
      final reportRows = await _client
          .from('reports')
          .select(_reportColumns)
          .eq('region_id', regionId)
          .order('created_at', ascending: false);

      final notificationRows = await _client
          .from('notifications')
          .select(_notificationColumns)
          .eq('user_id', profile.id)
          .eq('is_read', false)
          .order('created_at', ascending: false);

      debugPrint(
        '[AdminDashboard] auth.uid=${_client.auth.currentUser?.id}, '
        'profile.role=${profile.role.name}, '
        'profile.regionId(UI)=$regionId, '
        'filter=(reports.region_id=$regionId; '
        'notifications.user_id=${profile.id}, is_read=false), '
        'rawReports=${(reportRows as List).length}, '
        'rawNotifications=${(notificationRows as List).length}',
      );

      final reports = _parseReports(reportRows);
      final notifications = _parseNotifications(notificationRows);

      return AdminDashboardSummary.fromData(
        regionId: regionId,
        reports: reports,
        notifications: notifications,
      );
    });
  }

  List<DashboardReportItem> _parseReports(dynamic rows) {
    if (rows is! List) {
      throw const FormatException('Respons daftar laporan tidak valid');
    }
    return rows
        .map(
          (row) => DashboardReportItem.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList();
  }

  List<DashboardNotificationItem> _parseNotifications(dynamic rows) {
    if (rows is! List) {
      throw const FormatException('Respons daftar notifikasi tidak valid');
    }
    return rows
        .map(
          (row) => DashboardNotificationItem.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList();
  }

  Future<T> _execute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on DashboardFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw DashboardFailure(_postgrestMessage(error));
    } on AuthException {
      throw const DashboardFailure(
        'Sesi autentikasi tidak valid. Silakan login kembali.',
      );
    } on FormatException {
      throw const DashboardFailure(
        'Data ringkasan dashboard tidak dapat diproses.',
      );
    } catch (_) {
      throw const DashboardFailure(
        'Gagal memuat ringkasan dashboard. Periksa koneksi dan coba lagi.',
      );
    }
  }

  String _postgrestMessage(PostgrestException error) {
    final normalized = error.message.toLowerCase();
    if (normalized.contains('permission') || normalized.contains('rls')) {
      return 'Anda tidak memiliki izin untuk memuat ringkasan ini.';
    }
    return 'Gagal memuat data dashboard dari server. Periksa koneksi dan coba lagi.';
  }
}
