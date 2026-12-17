import 'package:flutter/foundation.dart';

import '../../data/notification_repository.dart';
import '../../models/app_notification.dart';

enum NotificationStatus { initial, loading, data, error }

class NotificationProvider extends ChangeNotifier {
  NotificationProvider({required NotificationRepository repository})
    : _repository = repository;

  final NotificationRepository _repository;

  NotificationStatus _status = NotificationStatus.initial;
  List<AppNotification> _notifications = const [];
  final Set<String> _markingAsRead = {};
  String? _errorMessage;
  String? _actionErrorMessage;

  NotificationStatus get status => _status;
  List<AppNotification> get notifications => _notifications;
  Set<String> get markingAsRead => Set.unmodifiable(_markingAsRead);
  String? get errorMessage => _errorMessage;
  String? get actionErrorMessage => _actionErrorMessage;
  bool get isLoading => _status == NotificationStatus.loading;
  bool get hasEmptyData =>
      _status == NotificationStatus.data && _notifications.isEmpty;

  Future<void> loadNotifications() async {
    _status = NotificationStatus.loading;
    _errorMessage = null;
    _actionErrorMessage = null;
    notifyListeners();

    try {
      _notifications = await _repository.fetchNotifications();
      _status = NotificationStatus.data;
    } on NotificationFailure catch (failure) {
      _errorMessage = failure.message;
      _status = NotificationStatus.error;
    }
    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    final notification = _notifications
        .where((item) => item.id == notificationId)
        .firstOrNull;
    if (notification == null ||
        notification.isRead ||
        _markingAsRead.contains(notificationId)) {
      return;
    }

    _markingAsRead.add(notificationId);
    _actionErrorMessage = null;
    notifyListeners();
    try {
      await _repository.markAsRead(notificationId);
      _notifications = List.unmodifiable(
        _notifications
            .map(
              (item) => item.id == notificationId
                  ? item.copyWith(isRead: true)
                  : item,
            )
            .toList(growable: false),
      );
    } on NotificationFailure catch (failure) {
      _actionErrorMessage = failure.message;
    } finally {
      _markingAsRead.remove(notificationId);
      notifyListeners();
    }
  }
}
