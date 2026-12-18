import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

class SupabaseReportSubmissionRepository implements ReportSubmissionRepository {
  SupabaseReportSubmissionRepository({SupabaseClient? client})
    : _client = client;

  static const String _bucketName = 'bhabin-private-media';
  static const String _defaultRegionId = '5108060';

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? Supabase.instance.client;

  @override
  Future<Report> submit(ReportSubmission submission) async {
    final session = _supabase.auth.currentSession;
    final user = session?.user ?? _supabase.auth.currentUser;
    if (session == null || user == null) {
      throw const ReportSubmissionFailure(
        'Sesi login tidak aktif atau sudah berakhir. Silakan login kembali.',
      );
    }

    final reportId = _generateUuidV4();
    final uploadedPaths = <String>[];
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    try {
      for (var index = 0; index < submission.photos.length; index++) {
        final photo = submission.photos[index];
        final bytes = await _readPhotoBytes(photo);
        final mediaInfo = _resolveMediaType(photo, bytes);
        final storagePath =
            'reports/${user.id}/$reportId/${index + 1}_$timestamp.${mediaInfo.extension}';

        await _supabase.storage
            .from(_bucketName)
            .uploadBinary(
              storagePath,
              bytes,
              fileOptions: FileOptions(
                contentType: mediaInfo.contentType,
                upsert: false,
              ),
            );
        uploadedPaths.add(storagePath);
      }

      final insertedReport = await _supabase
          .from('reports')
          .insert({
            'id': reportId,
            'reporter_id': user.id,
            'title': submission.title,
            'category': submission.category,
            'description': submission.description,
            'image_url': uploadedPaths.first,
            'latitude': submission.coordinates.latitude,
            'longitude': submission.coordinates.longitude,
            'region_id': _defaultRegionId,
            'status': 'Menunggu Verifikasi',
          })
          .select()
          .single();

      await _supabase.from('report_photos').insert([
        for (var index = 0; index < uploadedPaths.length; index++)
          {
            'report_id': reportId,
            'storage_path': uploadedPaths[index],
            'display_order': index + 1,
          },
      ]);

      return Report.fromJson(insertedReport);
    } on StorageException catch (error, stackTrace) {
      debugPrint(
        'Report photo upload StorageException: ${error.message} '
        '(statusCode: ${error.statusCode})\n$stackTrace',
      );
      throw ReportSubmissionFailure(
        'Gagal mengunggah foto laporan ke Storage: ${error.message}',
      );
    } on PostgrestException catch (error, stackTrace) {
      debugPrint(
        'Report insert PostgrestException: ${error.message} '
        '(code: ${error.code}, details: ${error.details})\n$stackTrace',
      );
      throw ReportSubmissionFailure(
        'Gagal menyimpan laporan ke database: ${error.message}',
      );
    } on ReportSubmissionFailure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('Report submission unexpected error: $error\n$stackTrace');
      throw const ReportSubmissionFailure(
        'Terjadi gangguan saat mengirim laporan. Silakan coba lagi.',
      );
    }
  }

  Future<Uint8List> _readPhotoBytes(PickedPhoto photo) async {
    if (photo.bytes != null && photo.bytes!.isNotEmpty) {
      return photo.bytes!;
    }
    if (!kIsWeb && photo.path.trim().isNotEmpty) {
      return File(photo.path).readAsBytes();
    }
    throw const ReportSubmissionFailure(
      'Data foto tidak tersedia. Silakan pilih ulang foto laporan.',
    );
  }

  _MediaTypeInfo _resolveMediaType(PickedPhoto photo, Uint8List bytes) {
    final normalizedMime = photo.mimeType
        ?.trim()
        .toLowerCase()
        .split(';')
        .first;
    if (normalizedMime == 'image/png') {
      return const _MediaTypeInfo(extension: 'png', contentType: 'image/png');
    }
    if (normalizedMime == 'image/jpeg' || normalizedMime == 'image/jpg') {
      return const _MediaTypeInfo(extension: 'jpg', contentType: 'image/jpeg');
    }

    final candidateName = (photo.name != null && photo.name!.trim().isNotEmpty)
        ? photo.name!.toLowerCase()
        : photo.path.toLowerCase();
    if (candidateName.endsWith('.png')) {
      return const _MediaTypeInfo(extension: 'png', contentType: 'image/png');
    }
    if (candidateName.endsWith('.jpeg')) {
      return const _MediaTypeInfo(
        extension: 'jpeg',
        contentType: 'image/jpeg',
      );
    }
    if (candidateName.endsWith('.jpg')) {
      return const _MediaTypeInfo(extension: 'jpg', contentType: 'image/jpeg');
    }

    // Cek header PNG: 89 50 4E 47
    if (bytes.length >= 4 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return const _MediaTypeInfo(extension: 'png', contentType: 'image/png');
    }

    return const _MediaTypeInfo(extension: 'jpg', contentType: 'image/jpeg');
  }

  String _generateUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int value) => value.toRadixString(16).padLeft(2, '0');
    final b = bytes.map(hex).toList(growable: false);
    return '${b[0]}${b[1]}${b[2]}${b[3]}-'
        '${b[4]}${b[5]}-'
        '${b[6]}${b[7]}-'
        '${b[8]}${b[9]}-'
        '${b[10]}${b[11]}${b[12]}${b[13]}${b[14]}${b[15]}';
  }
}

class _MediaTypeInfo {
  const _MediaTypeInfo({required this.extension, required this.contentType});

  final String extension;
  final String contentType;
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
