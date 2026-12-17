import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

class SupabaseReportMapDataSource implements ReportMapDataSource {
  const SupabaseReportMapDataSource(this._client);

  final SupabaseClient _client;

  static const _reportColumns =
      'report_number, title, category, status, region_id, latitude, '
      'longitude, location_name';

  @override
  Future<List<MapReportPoint>> fetchPoints(String adminRegionId) async {
    try {
      final rows = await _client
          .from('reports')
          .select(_reportColumns)
          .eq('region_id', adminRegionId)
          .order('created_at', ascending: false);
      debugPrint(
        '[AdminMap] auth.uid=${_client.auth.currentUser?.id}, '
        'filter=(reports.region_id=$adminRegionId), rawPoints=${rows.length}',
      );
      return rows
          .map((row) => MapReportPoint.fromJson(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    } on FormatException {
      throw const ReportMapDataException(
        type: ReportMapDataErrorType.invalidData,
        message: 'Data laporan peta yang diterima tidak valid.',
      );
    } on PostgrestException catch (error) {
      final normalizedMessage = error.message.toLowerCase();
      final isPermissionError =
          normalizedMessage.contains('permission') ||
          normalizedMessage.contains('rls');
      throw ReportMapDataException(
        type: ReportMapDataErrorType.unavailable,
        message: isPermissionError
            ? 'Anda tidak memiliki izin untuk memuat laporan di wilayah tugas ini.'
            : 'Data peta gagal dimuat dari server. Periksa koneksi dan coba lagi.',
      );
    } on AuthException {
      throw const ReportMapDataException(
        type: ReportMapDataErrorType.unavailable,
        message: 'Sesi tidak valid. Silakan login kembali.',
      );
    } on SocketException {
      throw const ReportMapDataException(
        type: ReportMapDataErrorType.connection,
        message:
            'Tidak dapat terhubung ke layanan peta. Periksa koneksi internet.',
      );
    }
  }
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
