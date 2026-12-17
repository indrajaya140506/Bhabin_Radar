import '../../../core/services/image_picker_service.dart';
import '../../../core/services/location_service.dart';
import '../models/report.dart';

class ReportSubmission {
  const ReportSubmission({
    required this.title,
    required this.category,
    required this.description,
    required this.photos,
    required this.coordinates,
  });

  final String title;
  final String category;
  final String description;
  final List<PickedPhoto> photos;
  final Coordinates coordinates;
}

abstract interface class ReportSubmissionRepository {
  Future<Report> submit(ReportSubmission submission);
}

class ReportSubmissionFailure implements Exception {
  const ReportSubmissionFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class BlockedReportSubmissionRepository implements ReportSubmissionRepository {
  const BlockedReportSubmissionRepository();

  @override
  Future<Report> submit(ReportSubmission submission) {
    throw const ReportSubmissionFailure(
      'Pengiriman laporan belum tersedia. Integrasi backend menunggu '
      'keputusan kontrak media dan nomor laporan.',
    );
  }
}
