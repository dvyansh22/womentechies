import 'package:flutter/foundation.dart';

import '../../core/services/notification_service.dart';
import '../../features/notifications/notification_controller.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider({required this.controller});

  final NotificationController controller;

  bool _isLoading = false;
  String? _errorMessage;
  List<SafetyNotification> _notifications = const <SafetyNotification>[];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<SafetyNotification> get notifications => _notifications;
  int get unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  Future<void> loadNotifications({bool forceRefresh = false}) async {
    if (_isLoading || (!forceRefresh && _notifications.isNotEmpty)) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _notifications = await controller.loadNotifications();
    } catch (_) {
      _errorMessage = 'Unable to fetch notifications.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAllRead() async {
    await controller.markAllRead(_notifications);
    _notifications = _notifications
        .map((notification) => notification.copyWith(isRead: true))
        .toList();
    notifyListeners();
  }
}
