import '../../core/services/notification_service.dart';

class NotificationController {
  NotificationController({required this.service});

  final NotificationService service;

  Future<List<SafetyNotification>> loadNotifications() {
    return service.fetchNotifications();
  }

  Future<void> markAllRead(List<SafetyNotification> notifications) {
    return service.markAllRead(notifications);
  }
}
