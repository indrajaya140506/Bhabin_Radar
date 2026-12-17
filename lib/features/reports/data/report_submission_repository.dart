import '../../../core/services/image_picker_service.dart';
import '../../../core/services/location_service.dart';
import '../models/report.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

class SupabaseReportSubmissionRepository implements ReportSubmissionRepository {
  SupabaseReportSubmissionRepository(this._client);

  final SupabaseClient _client;
  static const String _privateBucket = 'bhabin-private-media';
  static const String _pendingImageUrl = 'pending://upload';

  @override
  Future<Report> submit(ReportSubmission submission) {
    return _execute(() async {
      final user = _requireCurrentUser();
      for (final photo in submission.photos) {
        if (photo.bytes == null || photo.bytes!.isEmpty) {
          throw const ReportSubmissionFailure(
            'Data foto tidak tersedia. Pilih foto kembali.',
          );
        }
      }

      final inserted = await _client
          .from('reports')
          .insert({
            'reporter_id': user.id,
            'title': submission.title,
            'category': submission.category,
            'description': submission.description,
            'image_url': _pendingImageUrl,
            'latitude': submission.coordinates.latitude,
            'longitude': submission.coordinates.longitude,
            'location_name': null,
            'region_id': null,
          })
          .select()
          .single();

      final report = Report.fromJson(Map<String, dynamic>.from(inserted));
      final uploadedPaths = <String>[];

      for (var index = 0; index < submission.photos.length; index++) {
        final photo = submission.photos[index];
        final bytes = photo.bytes!;
        final extension = _fileExtension(photo);
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final storagePath =
            'reports/${report.id}/${timestamp}_$index.$extension';

        await _client.storage
            .from(_privateBucket)
            .uploadBinary(
              storagePath,
              bytes,
              fileOptions: FileOptions(
                upsert: false,
                contentType: extension == 'png' ? 'image/png' : 'image/jpeg',
              ),
            );
        uploadedPaths.add(storagePath);
      }

      await _client.rpc(
        'attach_report_media',
        params: {'p_report_id': report.id, 'p_media_url': uploadedPaths.first},
      );

      final attached = await _client
          .from('reports')
          .select()
          .eq('id', report.id)
          .single();
      return Report.fromJson(Map<String, dynamic>.from(attached));
    });
  }

  User _requireCurrentUser() {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const ReportSubmissionFailure(
        'Sesi tidak aktif. Silakan login kembali.',
      );
    }
    return user;
  }

  String _fileExtension(PickedPhoto photo) {
    final normalizedMime = photo.mimeType?.toLowerCase();
    if (normalizedMime == 'image/png') {
      return 'png';
    }
    final path = photo.path.replaceAll('\\', '/').toLowerCase();
    if (path.endsWith('.png')) {
      return 'png';
    }
    return 'jpg';
  }

  Future<T> _execute<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ReportSubmissionFailure {
      rethrow;
    } on AuthException catch (error) {
      throw ReportSubmissionFailure(
        error.message.isNotEmpty
            ? 'Gagal autentikasi: ${error.message}'
            : 'Gagal autentikasi.',
      );
    } on StorageException catch (error) {
      throw ReportSubmissionFailure(
        error.message.isNotEmpty
            ? 'Gagal mengunggah foto: ${error.message}'
            : 'Gagal mengunggah foto laporan.',
      );
    } on PostgrestException catch (error) {
      throw ReportSubmissionFailure(
        error.message.isNotEmpty
            ? 'Gagal menyimpan laporan: ${error.message}'
            : 'Gagal menyimpan laporan.',
      );
    } on FormatException catch (error) {
      throw ReportSubmissionFailure(error.message);
    } catch (_) {
      throw const ReportSubmissionFailure(
        'Laporan tidak dapat dikirim. Periksa koneksi dan coba kembali.',
      );
    }
  }
}
