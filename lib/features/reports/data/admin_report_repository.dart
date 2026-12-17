import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// T09 read-only projection; map it from the shared T06 model when available.
class AdminReportView {
  const AdminReportView({
    required this.id,
    required this.reportNumber,
    required this.reporterName,
    required this.title,
    required this.category,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.latitude,
    required this.longitude,
    required this.locationName,
    required this.regionId,
  });

  final String id;
  final String reportNumber;
  final String reporterName;
  final String title;
  final String category;
  final String description;
  final String status;
  final DateTime createdAt;
  final double latitude;
  final double longitude;
  final String? locationName;
  final String? regionId;

  factory AdminReportView.fromJson(Map<String, dynamic> json) {
    final reporter = json['reporter'];
    if (reporter is! Map<String, dynamic>) {
      throw const FormatException('Missing reporter profile');
    }
    final reporterName = reporter['full_name'];
    if (reporterName is! String) {
      throw const FormatException('Invalid reporter name');
    }

    final latitude = json['latitude'];
    final longitude = json['longitude'];
    final createdAt = json['created_at'];
    if (latitude is! num ||
        longitude is! num ||
        createdAt is! String ||
        DateTime.tryParse(createdAt) == null) {
      throw const FormatException('Invalid report coordinates or date');
    }

    return AdminReportView(
      id: _requiredString(json, 'id'),
      reportNumber: _requiredString(json, 'report_number'),
      reporterName: reporterName,
      title: _requiredString(json, 'title'),
      category: _requiredString(json, 'category'),
      description: _requiredString(json, 'description'),
      status: _requiredString(json, 'status'),
      createdAt: DateTime.parse(createdAt),
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      locationName: _optionalString(json, 'location_name'),
      regionId: _optionalString(json, 'region_id'),
    );
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Missing or invalid report field: $key');
    }
    return value;
  }

  static String? _optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) {
      return null;
    }
    if (value is String) {
      return value;
    }
    throw FormatException('Invalid report field: $key');
  }
}

class AdminReportFailure implements Exception {
  const AdminReportFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class AdminReportRepository {
  Future<List<AdminReportView>> fetchReports();

  Future<AdminReportView> fetchReport(String reportId);
}

class SupabaseAdminReportRepository implements AdminReportRepository {
  SupabaseAdminReportRepository(this._client);

  final SupabaseClient _client;

  static const _reportColumns =
      'id, report_number, reporter_id, title, category, description, '
      'latitude, longitude, location_name, region_id, status, created_at, '
      'reporter:profiles!reports_reporter_id_fkey(full_name)';

  @override
  Future<List<AdminReportView>> fetchReports() {
    return _execute(() async {
      final rows = await _client
          .from('reports')
          .select(_reportColumns)
          .order('created_at', ascending: false);
      debugPrint(
        '[AdminReportList] auth.uid=${_client.auth.currentUser?.id}, '
        'filter=(none; relies on RLS), rawReports=${rows.length}',
      );
      return rows
          .map(
            (row) => AdminReportView.fromJson(Map<String, dynamic>.from(row)),
          )
          .toList();
    });
  }

  @override
  Future<AdminReportView> fetchReport(String reportId) {
    return _execute(() async {
      final row = await _client
          .from('reports')
          .select(_reportColumns)
          .eq('id', reportId)
          .maybeSingle();
      if (row == null) {
        throw const AdminReportFailure(
          'Laporan tidak ditemukan atau tidak dapat diakses.',
        );
      }
      return AdminReportView.fromJson(Map<String, dynamic>.from(row));
    });
  }

  Future<T> _execute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on AdminReportFailure {
      rethrow;
    } on PostgrestException {
      throw const AdminReportFailure(
        'Data laporan tidak dapat dimuat. Periksa koneksi dan hak akses.',
      );
    } on SocketException {
      throw const AdminReportFailure(
        'Tidak dapat terhubung ke layanan laporan. Periksa koneksi internet.',
      );
    } on FormatException {
      throw const AdminReportFailure('Data laporan yang diterima tidak valid.');
    }
  }
}
