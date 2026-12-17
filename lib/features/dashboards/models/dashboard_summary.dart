import 'package:flutter/foundation.dart';

/// Report statuses defined in PRD section 6, with compatibility mapping for
/// legacy labels used in the initial T03 SQL constraint.
enum DashboardReportStatus {
  menungguVerifikasi('Menunggu Verifikasi'),
  diverifikasi('Diverifikasi'),
  diproses('Diproses'),
  selesai('Selesai'),
  ditolak('Ditolak');

  const DashboardReportStatus(this.label);

  final String label;

  static DashboardReportStatus fromRaw(String raw) {
    return switch (raw.trim()) {
      'Menunggu Verifikasi' => DashboardReportStatus.menungguVerifikasi,
      'Diverifikasi' => DashboardReportStatus.diverifikasi,
      'Diproses' ||
      'Sedang Diproses' ||
      'Dalam Penanganan' => DashboardReportStatus.diproses,
      'Selesai' => DashboardReportStatus.selesai,
      'Ditolak' => DashboardReportStatus.ditolak,
      _ => throw FormatException('Status laporan tidak dikenal: $raw'),
    };
  }
}

@immutable
class DashboardReportItem {
  const DashboardReportItem({
    required this.id,
    required this.reportNumber,
    required this.title,
    required this.category,
    required this.status,
    required this.createdAt,
    required this.reporterId,
    this.regionId,
  });

  final String id;
  final String reportNumber;
  final String title;
  final String category;
  final DashboardReportStatus status;
  final DateTime createdAt;
  final String reporterId;
  final String? regionId;

  factory DashboardReportItem.fromJson(Map<String, dynamic> json) {
    final createdAtRaw = _requiredString(json, 'created_at');
    final createdAt = DateTime.tryParse(createdAtRaw);
    if (createdAt == null) {
      throw const FormatException('Format tanggal laporan tidak valid');
    }

    return DashboardReportItem(
      id: _requiredString(json, 'id'),
      reportNumber: _requiredString(json, 'report_number'),
      title: _requiredString(json, 'title'),
      category: _requiredString(json, 'category'),
      status: DashboardReportStatus.fromRaw(_requiredString(json, 'status')),
      createdAt: createdAt,
      reporterId: _requiredString(json, 'reporter_id'),
      regionId: _optionalString(json, 'region_id'),
    );
  }
}

@immutable
class DashboardNotificationItem {
  const DashboardNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
    this.reportId,
  });

  final String id;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;
  final String? reportId;

  factory DashboardNotificationItem.fromJson(Map<String, dynamic> json) {
    final createdAtRaw = _requiredString(json, 'created_at');
    final createdAt = DateTime.tryParse(createdAtRaw);
    if (createdAt == null) {
      throw const FormatException('Format tanggal notifikasi tidak valid');
    }

    final isReadRaw = json['is_read'];
    if (isReadRaw is! bool) {
      throw const FormatException('Field is_read notifikasi tidak valid');
    }

    return DashboardNotificationItem(
      id: _requiredString(json, 'id'),
      title: _requiredString(json, 'title'),
      message: _requiredString(json, 'message'),
      isRead: isReadRaw,
      createdAt: createdAt,
      reportId: _optionalString(json, 'report_id'),
    );
  }
}

@immutable
class UserDashboardSummary {
  const UserDashboardSummary({
    required this.userId,
    required this.fullName,
    required this.totalReports,
    required this.pendingCount,
    required this.verifiedCount,
    required this.inProgressCount,
    required this.completedCount,
    required this.rejectedCount,
    required this.recentReports,
  });

  final String userId;
  final String fullName;
  final int totalReports;
  final int pendingCount;
  final int verifiedCount;
  final int inProgressCount;
  final int completedCount;
  final int rejectedCount;
  final List<DashboardReportItem> recentReports;

  bool get isEmpty => totalReports == 0 && recentReports.isEmpty;

  /// Aggregates only reports owned by [userId] as a client-side defense in
  /// addition to backend RLS.
  factory UserDashboardSummary.fromReports({
    required String userId,
    required String fullName,
    required List<DashboardReportItem> reports,
    int recentLimit = 5,
  }) {
    final ownedReports =
        reports.where((report) => report.reporterId == userId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    var pendingCount = 0;
    var verifiedCount = 0;
    var inProgressCount = 0;
    var completedCount = 0;
    var rejectedCount = 0;

    for (final report in ownedReports) {
      switch (report.status) {
        case DashboardReportStatus.menungguVerifikasi:
          pendingCount++;
        case DashboardReportStatus.diverifikasi:
          verifiedCount++;
        case DashboardReportStatus.diproses:
          inProgressCount++;
        case DashboardReportStatus.selesai:
          completedCount++;
        case DashboardReportStatus.ditolak:
          rejectedCount++;
      }
    }

    return UserDashboardSummary(
      userId: userId,
      fullName: fullName.trim().isEmpty ? 'Warga' : fullName.trim(),
      totalReports: ownedReports.length,
      pendingCount: pendingCount,
      verifiedCount: verifiedCount,
      inProgressCount: inProgressCount,
      completedCount: completedCount,
      rejectedCount: rejectedCount,
      recentReports: List<DashboardReportItem>.unmodifiable(
        ownedReports.take(recentLimit),
      ),
    );
  }
}

@immutable
class AdminDashboardSummary {
  const AdminDashboardSummary({
    required this.regionId,
    required this.totalReports,
    required this.newReportsCount,
    required this.inProgressCount,
    required this.completedCount,
    required this.rejectedCount,
    required this.recentReports,
    required this.unreadNotificationCount,
    required this.unreadNotifications,
    this.regionName,
  });

  final String regionId;
  final String? regionName;
  final int totalReports;
  final int newReportsCount;
  final int inProgressCount;
  final int completedCount;
  final int rejectedCount;
  final List<DashboardReportItem> recentReports;
  final int unreadNotificationCount;
  final List<DashboardNotificationItem> unreadNotifications;

  bool get isEmpty => totalReports == 0 && recentReports.isEmpty;

  /// Aggregates only reports matching [regionId] as a client-side defense in
  /// addition to backend RLS.
  factory AdminDashboardSummary.fromData({
    required String regionId,
    String? regionName,
    required List<DashboardReportItem> reports,
    required List<DashboardNotificationItem> notifications,
    int recentLimit = 5,
    int notificationLimit = 3,
  }) {
    final normalizedRegion = regionId.trim();
    final scopedReports =
        reports
            .where((report) => report.regionId?.trim() == normalizedRegion)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    var newReportsCount = 0;
    var inProgressCount = 0;
    var completedCount = 0;
    var rejectedCount = 0;

    for (final report in scopedReports) {
      switch (report.status) {
        case DashboardReportStatus.menungguVerifikasi:
          newReportsCount++;
        case DashboardReportStatus.diverifikasi:
        case DashboardReportStatus.diproses:
          inProgressCount++;
        case DashboardReportStatus.selesai:
          completedCount++;
        case DashboardReportStatus.ditolak:
          rejectedCount++;
      }
    }

    final unreadNotifications =
        notifications.where((item) => !item.isRead).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return AdminDashboardSummary(
      regionId: normalizedRegion,
      regionName: regionName,
      totalReports: scopedReports.length,
      newReportsCount: newReportsCount,
      inProgressCount: inProgressCount,
      completedCount: completedCount,
      rejectedCount: rejectedCount,
      recentReports: List<DashboardReportItem>.unmodifiable(
        scopedReports.take(recentLimit),
      ),
      unreadNotificationCount: unreadNotifications.length,
      unreadNotifications: List<DashboardNotificationItem>.unmodifiable(
        unreadNotifications.take(notificationLimit),
      ),
    );
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Field wajib tidak valid atau kosong: $key');
  }
  return value;
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) {
    return null;
  }
  if (value is String) {
    return value;
  }
  throw FormatException('Field opsional tidak valid: $key');
}
