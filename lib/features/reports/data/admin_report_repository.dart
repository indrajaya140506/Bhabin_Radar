import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/report_update.dart';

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

class AdminReportPhoto {
  const AdminReportPhoto({
    required this.id,
    required this.displayOrder,
    required this.signedUrl,
  });

  final String id;
  final int displayOrder;
  final String signedUrl;

  factory AdminReportPhoto.fromJson(
    Map<String, dynamic> json, {
    required String signedUrl,
  }) {
    final id = json['id'];
    final displayOrder = json['display_order'];
    if (id is! String || id.isEmpty || displayOrder is! int) {
      throw const FormatException('Invalid report photo metadata');
    }

    return AdminReportPhoto(
      id: id,
      displayOrder: displayOrder,
      signedUrl: signedUrl,
    );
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

  Future<List<AdminReportPhoto>> fetchSignedReportPhotos(String reportId);

  Future<List<ReportUpdate>> fetchReportUpdates(String reportId);
}

class SupabaseAdminReportRepository implements AdminReportRepository {
  SupabaseAdminReportRepository(this._client);

  final SupabaseClient _client;

  static const _reportColumns =
      'id, report_number, reporter_id, title, category, description, '
      'latitude, longitude, location_name, region_id, status, created_at, '
      'reporter:profiles!reports_reporter_id_fkey(full_name)';
  static const _privateBucket = 'bhabin-private-media';
  static const _signedUrlExpirySeconds = 180;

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

  @override
  Future<List<AdminReportPhoto>> fetchSignedReportPhotos(String reportId) {
    return _execute(() async {
      final rows = await _client
          .from('report_photos')
          .select('id, storage_path, display_order')
          .eq('report_id', reportId)
          .order('display_order');

      final photos = <AdminReportPhoto>[];
      for (final row in rows) {
        final json = Map<String, dynamic>.from(row);
        final storagePath = _requiredString(json, 'storage_path');
        final signedUrl = await _client.storage
            .from(_privateBucket)
            .createSignedUrl(storagePath, _signedUrlExpirySeconds);
        photos.add(AdminReportPhoto.fromJson(json, signedUrl: signedUrl));
      }
      return photos;
    });
  }

  @override
  Future<List<ReportUpdate>> fetchReportUpdates(String reportId) {
    return _execute(() async {
      final rows = await _client
          .from('report_updates')
          .select(
            'id, report_id, admin_id, status, notes, evidence_url, created_at',
          )
          .eq('report_id', reportId)
          .order('created_at');
      return rows
          .map((row) => ReportUpdate.fromJson(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    });
  }

  Future<T> _execute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on AdminReportFailure {
      rethrow;
    } on PostgrestException catch (error) {
      debugPrint('[AdminReport] PostgREST error code=${error.code}');
      if (error.code == '42501') {
        throw const AdminReportFailure(
          'Akses laporan atau foto ditolak oleh kebijakan RLS.',
        );
      }
      throw const AdminReportFailure(
        'Data laporan tidak dapat dimuat. Periksa koneksi dan hak akses.',
      );
    } on StorageException catch (error) {
      debugPrint('[AdminReport] Storage error status=${error.statusCode}');
      throw AdminReportFailure(
        error.statusCode == '403'
            ? 'Akses foto laporan ditolak oleh Storage (403). Periksa kebijakan media privat.'
            : 'Foto laporan tidak dapat diakses. Periksa koneksi dan hak akses Storage.',
      );
    } on SocketException {
      throw const AdminReportFailure(
        'Tidak dapat terhubung ke layanan laporan. Periksa koneksi internet.',
      );
    } on FormatException {
      throw const AdminReportFailure('Data laporan yang diterima tidak valid.');
    }
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Missing or invalid report photo field: $key');
    }
    return value;
  }
}
