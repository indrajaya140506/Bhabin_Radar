import 'package:bhabin_radar/features/reports/data/admin_report_repository.dart';

class FakeAdminReportRepository implements AdminReportRepository {
  FakeAdminReportRepository({
    List<AdminReportView> reports = const [],
    this.failure,
  }) : _reports = reports;

  final List<AdminReportView> _reports;
  final AdminReportFailure? failure;

  @override
  Future<List<AdminReportView>> fetchReports() async {
    if (failure case final value?) {
      throw value;
    }
    return _reports;
  }

  @override
  Future<AdminReportView> fetchReport(String reportId) async {
    if (failure case final value?) {
      throw value;
    }
    return _reports.firstWhere(
      (report) => report.id == reportId,
      orElse: () => throw const AdminReportFailure(
        'Laporan tidak ditemukan atau tidak dapat diakses.',
      ),
    );
  }
}
