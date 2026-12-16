import '../models/map_report_point.dart';

enum ReportMapDataErrorType { connection, invalidData, unavailable }

class ReportMapDataException implements Exception {
  const ReportMapDataException({required this.type, required this.message});

  final ReportMapDataErrorType type;
  final String message;

  @override
  String toString() => message;
}

abstract class ReportMapDataSource {
  Future<List<MapReportPoint>> fetchPoints(String adminRegionId);
}

class InMemoryReportMapDataSource implements ReportMapDataSource {
  InMemoryReportMapDataSource({List<MapReportPoint>? points, this.failure})
    : points = points ?? const [];

  final List<MapReportPoint> points;
  final ReportMapDataException? failure;

  @override
  Future<List<MapReportPoint>> fetchPoints(String adminRegionId) async {
    if (failure != null) {
      throw failure!;
    }
    return points
        .where((point) => point.regionId == adminRegionId)
        .toList(growable: false);
  }
}

abstract class ReportMapRepository {
  Future<List<MapReportPoint>> fetchForAdminRegion(String adminRegionId);
}

class ReportMapRepositoryImpl implements ReportMapRepository {
  ReportMapRepositoryImpl({required this.dataSource});

  final ReportMapDataSource dataSource;

  @override
  Future<List<MapReportPoint>> fetchForAdminRegion(String adminRegionId) async {
    if (adminRegionId.trim().isEmpty) {
      throw const ReportMapDataException(
        type: ReportMapDataErrorType.invalidData,
        message: 'Wilayah tugas Admin tidak tersedia.',
      );
    }

    try {
      final points = await dataSource.fetchPoints(adminRegionId);
      final validPoints = points
          .where((point) {
            return point.regionId == adminRegionId && point.hasValidCoordinates;
          })
          .toList(growable: false);

      if (validPoints.length != points.length) {
        throw const ReportMapDataException(
          type: ReportMapDataErrorType.invalidData,
          message: 'Sebagian data titik laporan tidak valid.',
        );
      }
      return validPoints;
    } on ReportMapDataException {
      rethrow;
    } catch (_) {
      throw const ReportMapDataException(
        type: ReportMapDataErrorType.connection,
        message:
            'Data peta tidak dapat dimuat. Periksa koneksi lalu coba lagi.',
      );
    }
  }
}
