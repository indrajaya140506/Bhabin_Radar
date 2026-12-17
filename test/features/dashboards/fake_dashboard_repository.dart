import 'dart:async';

import 'package:bhabin_radar/features/auth/models/profile.dart';
import 'package:bhabin_radar/features/dashboards/data/dashboard_repository.dart';
import 'package:bhabin_radar/features/dashboards/models/dashboard_summary.dart';

class FakeDashboardRepository implements DashboardRepository {
  FakeDashboardRepository({
    this.reports = const [],
    this.notifications = const [],
    this.userFailure,
    this.adminFailure,
    this.completer,
  });

  List<DashboardReportItem> reports;
  List<DashboardNotificationItem> notifications;
  DashboardFailure? userFailure;
  DashboardFailure? adminFailure;
  Completer<void>? completer;
  int userCalls = 0;
  int adminCalls = 0;

  @override
  Future<UserDashboardSummary> fetchUserSummary({
    required Profile profile,
  }) async {
    userCalls++;
    if (profile.role != ProfileRole.user) {
      throw const DashboardFailure(
        'Dashboard User hanya tersedia untuk akun masyarakat.',
      );
    }
    if (completer case final activeCompleter?) {
      await activeCompleter.future;
    }
    if (userFailure case final failure?) {
      throw failure;
    }
    return UserDashboardSummary.fromReports(
      userId: profile.id,
      fullName: profile.fullName,
      reports: reports,
    );
  }

  @override
  Future<AdminDashboardSummary> fetchAdminSummary({
    required Profile profile,
  }) async {
    adminCalls++;
    if (profile.role != ProfileRole.admin) {
      throw const DashboardFailure(
        'Dashboard Admin hanya tersedia untuk akun petugas.',
      );
    }
    final regionId = profile.regionId?.trim();
    if (regionId == null || regionId.isEmpty) {
      throw const DashboardFailure(
        'Wilayah tugas Admin belum ditetapkan. Hubungi pengelola sistem.',
      );
    }
    if (completer case final activeCompleter?) {
      await activeCompleter.future;
    }
    if (adminFailure case final failure?) {
      throw failure;
    }
    return AdminDashboardSummary.fromData(
      regionId: regionId,
      reports: reports,
      notifications: notifications,
    );
  }
}
