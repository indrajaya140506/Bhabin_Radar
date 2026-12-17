import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bhabin_radar/features/notifications/data/notification_repository.dart';
import 'package:bhabin_radar/features/notifications/models/app_notification.dart';
import 'package:bhabin_radar/features/notifications/presentation/providers/notification_provider.dart';
import 'package:bhabin_radar/features/notifications/presentation/screens/admin_notifications_screen.dart';
import 'package:bhabin_radar/features/notifications/presentation/screens/user_notifications_screen.dart';

class FakeNotificationRepository implements NotificationRepository {
  FakeNotificationRepository({
    this.notifications = const [],
    this.currentUserId = 'user-1',
    this.fetchFailure,
    this.markFailure,
    this.fetchCompleter,
  });

  List<AppNotification> notifications;
  final String currentUserId;
  NotificationFailure? fetchFailure;
  NotificationFailure? markFailure;
  Completer<void>? fetchCompleter;
  final List<String> markedIds = [];

  @override
  Future<List<AppNotification>> fetchNotifications() async {
    if (fetchCompleter case final completer?) {
      await completer.future;
    }
    if (fetchFailure case final failure?) {
      throw failure;
    }
    return notifications
        .where((notification) => notification.userId == currentUserId)
        .toList(growable: false);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    if (markFailure case final failure?) {
      throw failure;
    }
    final index = notifications.indexWhere(
      (notification) =>
          notification.id == notificationId &&
          notification.userId == currentUserId,
    );
    if (index < 0) {
      throw const NotificationFailure(
        'Notifikasi tidak ditemukan atau Anda tidak memiliki akses.',
      );
    }
    markedIds.add(notificationId);
    notifications = [
      for (var i = 0; i < notifications.length; i++)
        if (i == index)
          notifications[i].copyWith(isRead: true)
        else
          notifications[i],
    ];
  }
}

void main() {
  final notifications = [
    _notification(id: 'notification-1', userId: 'user-1'),
    _notification(id: 'notification-2', userId: 'user-2', isRead: true),
  ];

  group('AppNotification', () {
    test('maps the existing notifications table shape', () {
      final notification = _notification(
        id: 'notification-1',
        userId: 'user-1',
      );
      final decoded = AppNotification.fromJson(notification.toJson());

      expect(decoded.id, notification.id);
      expect(decoded.userId, notification.userId);
      expect(decoded.reportId, notification.reportId);
      expect(decoded.isRead, isFalse);
      expect(decoded.createdAt, notification.createdAt);
    });

    test('rejects malformed notification rows', () {
      expect(
        () => AppNotification.fromJson({
          'id': 'notification-1',
          'user_id': 'user-1',
          'report_id': null,
          'title': 'Laporan baru',
          'message': 'Ada laporan baru.',
          'is_read': 'false',
          'created_at': DateTime.utc(2026, 12, 17).toIso8601String(),
        }),
        throwsFormatException,
      );
    });
  });

  group('NotificationProvider', () {
    test(
      'loads notifications with explicit loading and user-only data',
      () async {
        final completer = Completer<void>();
        final provider = NotificationProvider(
          repository: FakeNotificationRepository(
            notifications: notifications,
            fetchCompleter: completer,
          ),
        );
        addTearDown(provider.dispose);

        final loading = provider.loadNotifications();
        expect(provider.status, NotificationStatus.loading);

        completer.complete();
        await loading;

        expect(provider.status, NotificationStatus.data);
        expect(provider.notifications, hasLength(1));
        expect(provider.notifications.single.userId, 'user-1');
        expect(provider.hasEmptyData, isFalse);
      },
    );

    test('distinguishes empty state from error and supports retry', () async {
      final repository = FakeNotificationRepository(
        fetchFailure: const NotificationFailure('Koneksi gagal.'),
      );
      final provider = NotificationProvider(repository: repository);
      addTearDown(provider.dispose);

      await provider.loadNotifications();
      expect(provider.status, NotificationStatus.error);
      expect(provider.errorMessage, 'Koneksi gagal.');
      expect(provider.hasEmptyData, isFalse);

      repository.fetchFailure = null;
      await provider.loadNotifications();
      expect(provider.status, NotificationStatus.data);
      expect(provider.hasEmptyData, isTrue);
    });

    test('marks a notification read only after repository success', () async {
      final repository = FakeNotificationRepository(
        notifications: notifications,
      );
      final provider = NotificationProvider(repository: repository);
      addTearDown(provider.dispose);
      await provider.loadNotifications();

      await provider.markAsRead('notification-1');

      expect(repository.markedIds, ['notification-1']);
      expect(provider.notifications.single.isRead, isTrue);
      expect(provider.actionErrorMessage, isNull);
    });

    test('preserves unread state and exposes mark-as-read errors', () async {
      final repository = FakeNotificationRepository(
        notifications: notifications,
        markFailure: const NotificationFailure('Gagal memperbarui.'),
      );
      final provider = NotificationProvider(repository: repository);
      addTearDown(provider.dispose);
      await provider.loadNotifications();

      await provider.markAsRead('notification-1');

      expect(provider.notifications.single.isRead, isFalse);
      expect(provider.actionErrorMessage, 'Gagal memperbarui.');
      expect(provider.markingAsRead, isEmpty);
    });
  });

  group('Notification screens', () {
    testWidgets('shows loading, then an empty state for User', (tester) async {
      final completer = Completer<void>();
      final provider = NotificationProvider(
        repository: FakeNotificationRepository(fetchCompleter: completer),
      );

      await tester.pumpWidget(
        _providerApp(provider, const UserNotificationsScreen()),
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('notification-loading')),
        findsOneWidget,
      );

      completer.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('notification-empty')), findsOneWidget);
      expect(find.text('Notifikasi User'), findsOneWidget);
    });

    testWidgets('shows error and retries loading for Admin', (tester) async {
      final repository = FakeNotificationRepository(
        fetchFailure: const NotificationFailure('Tidak dapat memuat.'),
      );
      final provider = NotificationProvider(repository: repository);

      await tester.pumpWidget(
        _providerApp(provider, const AdminNotificationsScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('notification-error')), findsOneWidget);
      expect(find.text('Tidak dapat memuat.'), findsOneWidget);

      repository.fetchFailure = null;
      await tester.tap(find.byKey(const ValueKey('notification-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('notification-empty')), findsOneWidget);
      expect(find.text('Notifikasi Admin'), findsOneWidget);
    });

    testWidgets('marks an unread notification as read from the list', (
      tester,
    ) async {
      final provider = NotificationProvider(
        repository: FakeNotificationRepository(notifications: notifications),
      );
      await provider.loadNotifications();

      await tester.pumpWidget(
        _providerApp(provider, const UserNotificationsScreen(autoLoad: false)),
      );
      expect(find.text('Laporan berhasil dikirim'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('notification-mark-read-notification-1')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('notification-mark-read-notification-1')),
      );
      await tester.pumpAndSettle();

      expect(provider.notifications.single.isRead, isTrue);
      expect(
        find.byKey(const ValueKey('notification-mark-read-notification-1')),
        findsNothing,
      );
    });
  });
}

AppNotification _notification({
  required String id,
  required String userId,
  bool isRead = false,
}) {
  return AppNotification(
    id: id,
    userId: userId,
    reportId: 'report-1',
    title: 'Laporan berhasil dikirim',
    message: 'Laporan Anda telah diterima.',
    isRead: isRead,
    createdAt: DateTime.utc(2026, 12, 17, 7),
  );
}

Widget _providerApp(NotificationProvider provider, Widget screen) {
  return ChangeNotifierProvider<NotificationProvider>.value(
    value: provider,
    child: MaterialApp(home: screen),
  );
}
