import 'package:bhabin_radar/features/reports/data/admin_report_repository.dart';
import 'package:bhabin_radar/features/reports/models/report_update.dart';

class FakeAdminReportRepository implements AdminReportRepository {
  FakeAdminReportRepository({
    List<AdminReportView> reports = const [],
    List<AdminReportPhoto> reportPhotos = const [],
    List<ReportUpdate> reportUpdates = const [],
    this.failure,
    this.photoFailure,
    this.updatesFailure,
  }) : _reports = reports,
       _reportPhotos = reportPhotos,
       _reportUpdates = reportUpdates;

  final List<AdminReportView> _reports;
  final List<AdminReportPhoto> _reportPhotos;
  final List<ReportUpdate> _reportUpdates;
  final AdminReportFailure? failure;
  final AdminReportFailure? photoFailure;
  final AdminReportFailure? updatesFailure;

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

  @override
  Future<List<AdminReportPhoto>> fetchSignedReportPhotos(
    String reportId,
  ) async {
    if (photoFailure case final value?) {
      throw value;
    }
    return _reportPhotos;
  }

  @override
  Future<List<ReportUpdate>> fetchReportUpdates(String reportId) async {
    if (updatesFailure case final value?) {
      throw value;
    }
    return _reportUpdates;
  }
}
