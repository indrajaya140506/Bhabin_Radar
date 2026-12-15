import 'package:supabase_flutter/supabase_flutter.dart';

class UserReportFailure implements Exception {
  const UserReportFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class UserReportSummary {
  const UserReportSummary({
    required this.id,
    required this.reportNumber,
    required this.reporterId,
    required this.title,
    required this.category,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String reportNumber;
  final String reporterId;
  final String title;
  final String category;
  final String status;
  final DateTime createdAt;

  factory UserReportSummary.fromJson(Map<String, dynamic> json) {
    return UserReportSummary(
      id: _requiredString(json, 'id'),
      reportNumber: _requiredString(json, 'report_number'),
      reporterId: _requiredString(json, 'reporter_id'),
      title: _requiredString(json, 'title'),
      category: _requiredString(json, 'category'),
      status: _requiredString(json, 'status'),
      createdAt: _requiredDateTime(json, 'created_at'),
    );
  }
}

class UserReportFollowUp {
  const UserReportFollowUp({
    required this.id,
    required this.reportId,
    required this.status,
    required this.notes,
    required this.evidenceUrl,
    required this.createdAt,
  });

  final String id;
  final String reportId;
  final String status;
  final String? notes;
  final String? evidenceUrl;
  final DateTime createdAt;

  factory UserReportFollowUp.fromJson(Map<String, dynamic> json) {
    return UserReportFollowUp(
      id: _requiredString(json, 'id'),
      reportId: _requiredString(json, 'report_id'),
      status: _requiredString(json, 'status'),
      notes: _optionalString(json, 'notes'),
      evidenceUrl: _optionalString(json, 'evidence_url'),
      createdAt: _requiredDateTime(json, 'created_at'),
    );
  }
}

class UserReportDetail {
  const UserReportDetail({
    required this.id,
    required this.reportNumber,
    required this.reporterId,
    required this.title,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.locationName,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.followUps,
  });

  final String id;
  final String reportNumber;
  final String reporterId;
  final String title;
  final String category;
  final String description;
  final String imageUrl;
  final double latitude;
  final double longitude;
  final String? locationName;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<UserReportFollowUp> followUps;

  factory UserReportDetail.fromJson(
    Map<String, dynamic> json, {
    List<UserReportFollowUp> followUps = const [],
  }) {
    return UserReportDetail(
      id: _requiredString(json, 'id'),
      reportNumber: _requiredString(json, 'report_number'),
      reporterId: _requiredString(json, 'reporter_id'),
      title: _requiredString(json, 'title'),
      category: _requiredString(json, 'category'),
      description: _requiredString(json, 'description'),
      imageUrl: _requiredString(json, 'image_url'),
      latitude: _requiredDouble(json, 'latitude'),
      longitude: _requiredDouble(json, 'longitude'),
      locationName: _optionalString(json, 'location_name'),
      status: _requiredString(json, 'status'),
      createdAt: _requiredDateTime(json, 'created_at'),
      updatedAt: _requiredDateTime(json, 'updated_at'),
      followUps: followUps,
    );
  }
}

abstract interface class UserReportRepository {
  Future<List<UserReportSummary>> fetchUserReports();

  Future<UserReportDetail> fetchUserReportDetail(String reportId);

  Future<String?> createSignedMediaUrl(String storagePath);
}

class SupabaseUserReportRepository implements UserReportRepository {
  SupabaseUserReportRepository(this._client);

  final SupabaseClient _client;

  static const String _privateBucket = 'bhabin-private-media';
  static const int _signedUrlExpirySeconds = 300;

  @override
  Future<List<UserReportSummary>> fetchUserReports() {
    return _execute(() async {
      final user = _requireCurrentUser();
      final rows = await _client
          .from('reports')
          .select(
            'id, report_number, reporter_id, title, category, status, created_at',
          )
          .eq('reporter_id', user.id)
          .order('created_at', ascending: false);

      return rows
          .map<UserReportSummary>(
            (row) => UserReportSummary.fromJson(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    });
  }

  @override
  Future<UserReportDetail> fetchUserReportDetail(String reportId) {
    return _execute(() async {
      final user = _requireCurrentUser();
      final reportRow = await _client
          .from('reports')
          .select(
            'id, report_number, reporter_id, title, category, description, image_url, latitude, longitude, location_name, status, created_at, updated_at',
          )
          .eq('id', reportId)
          .eq('reporter_id', user.id)
          .maybeSingle();

      if (reportRow == null) {
        throw const UserReportFailure(
          'Laporan tidak ditemukan atau Anda tidak memiliki akses.',
        );
      }

      final updateRows = await _client
          .from('report_updates')
          .select('id, report_id, status, notes, evidence_url, created_at')
          .eq('report_id', reportId)
          .order('created_at', ascending: true);

      final followUps = updateRows
          .map<UserReportFollowUp>(
            (row) =>
                UserReportFollowUp.fromJson(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);

      final detail = UserReportDetail.fromJson(
        Map<String, dynamic>.from(reportRow),
        followUps: followUps,
      );
      if (detail.reporterId != user.id) {
        throw const UserReportFailure(
          'Anda tidak berwenang melihat laporan ini.',
        );
      }
      return detail;
    });
  }

  @override
  Future<String?> createSignedMediaUrl(String storagePath) {
    return _execute(() async {
      _requireCurrentUser();
      final trimmed = storagePath.trim();
      if (trimmed.isEmpty) {
        return null;
      }
      return _client.storage
          .from(_privateBucket)
          .createSignedUrl(trimmed, _signedUrlExpirySeconds);
    });
  }

  User _requireCurrentUser() {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const UserReportFailure('Sesi tidak aktif. Silakan login kembali.');
    }
    return user;
  }

  Future<T> _execute<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on UserReportFailure {
      rethrow;
    } on StorageException catch (error) {
      throw UserReportFailure(
        error.message.isNotEmpty
            ? 'Gagal memuat media privat: ${error.message}'
            : 'Gagal memuat media privat.',
      );
    } on PostgrestException catch (error) {
      throw UserReportFailure(
        error.message.isNotEmpty ? error.message : 'Gagal memuat data laporan.',
      );
    } on FormatException catch (error) {
      throw UserReportFailure(error.message);
    } catch (_) {
      throw const UserReportFailure(
        'Terjadi kesalahan saat memuat laporan. Coba kembali.',
      );
    }
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('Field laporan tidak valid: $key');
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
  throw FormatException('Field laporan tidak valid: $key');
}

double _requiredDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) {
    return value.toDouble();
  }
  throw FormatException('Field koordinat tidak valid: $key');
}

DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  throw FormatException('Tanggal laporan tidak valid: $key');
}
