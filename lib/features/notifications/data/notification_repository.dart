import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_notification.dart';

class NotificationFailure implements Exception {
  const NotificationFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class NotificationRepository {
  Future<List<AppNotification>> fetchNotifications();

  Future<void> markAsRead(String notificationId);
}

class SupabaseNotificationRepository implements NotificationRepository {
  SupabaseNotificationRepository(this._client);

  final SupabaseClient _client;

  static const _notificationColumns =
      'id, user_id, report_id, title, message, is_read, created_at';

  @override
  Future<List<AppNotification>> fetchNotifications() {
    return _execute(() async {
      final user = _requireCurrentUser();
      final rows = await _client
          .from('notifications')
          .select(_notificationColumns)
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return rows
          .map<AppNotification>(
            (row) => AppNotification.fromJson(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    });
  }

  @override
  Future<void> markAsRead(String notificationId) {
    return _execute(() async {
      final user = _requireCurrentUser();
      final row = await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId)
          .eq('user_id', user.id)
          .select('id')
          .maybeSingle();

      if (row == null) {
        throw const NotificationFailure(
          'Notifikasi tidak ditemukan atau Anda tidak memiliki akses.',
        );
      }
    });
  }

  User _requireCurrentUser() {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const NotificationFailure(
        'Sesi tidak aktif. Silakan login kembali.',
      );
    }
    return user;
  }

  Future<T> _execute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on NotificationFailure {
      rethrow;
    } on PostgrestException catch (error) {
      if (error.code == '42501') {
        throw const NotificationFailure(
          'Anda tidak memiliki izin untuk mengakses notifikasi ini.',
        );
      }
      throw const NotificationFailure(
        'Gagal mengakses notifikasi. Periksa koneksi dan coba lagi.',
      );
    } on AuthException {
      throw const NotificationFailure(
        'Sesi autentikasi tidak valid. Silakan login kembali.',
      );
    } on FormatException {
      throw const NotificationFailure(
        'Data notifikasi dari server tidak dapat diproses.',
      );
    } on SocketException {
      throw const NotificationFailure(
        'Koneksi internet bermasalah. Periksa koneksi dan coba lagi.',
      );
    } on TimeoutException {
      throw const NotificationFailure(
        'Permintaan notifikasi melewati batas waktu. Coba lagi.',
      );
    }
  }
}
