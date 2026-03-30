import '../network/api_client.dart';
import '../network/api_service.dart';
import 'storage_service.dart';

class SafetyNotification {
  const SafetyNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.ctaLabel,
  });

  final String id;
  final String title;
  final String message;
  final String type;
  final DateTime createdAt;
  final bool isRead;
  final String? ctaLabel;

  SafetyNotification copyWith({bool? isRead}) {
    return SafetyNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      ctaLabel: ctaLabel,
    );
  }

  factory SafetyNotification.fromJson(Map<String, dynamic> json) {
    return SafetyNotification(
      id:
          json['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title']?.toString() ?? 'Safety update',
      message: json['message']?.toString() ?? 'Stay alert around your route.',
      type: json['type']?.toString() ?? 'info',
      createdAt:
          DateTime.tryParse(
            json['createdAt']?.toString() ?? json['timestamp']?.toString() ?? '',
          ) ??
          DateTime.now(),
      isRead: json['isRead'] == true || json['is_read'] == true,
      ctaLabel: json['ctaLabel']?.toString(),
    );
  }
}

class NotificationService {
  NotificationService({
    required this.apiService,
    required this.storageService,
  });

  final ApiService apiService;
  final StorageService storageService;

  Future<List<SafetyNotification>> fetchNotifications() async {
    final currentUser = await storageService.getCurrentUser();
    final userId = int.tryParse(currentUser?.id ?? '');
    if (userId == null) {
      return _seededNotifications();
    }

    try {
      final response = await apiService.fetchNotifications(userId: userId);
      final data = _extractMap(response['data']);
      final notifications = data['notifications'];
      if (notifications is List) {
        return notifications
            .whereType<Map>()
            .map((item) => SafetyNotification.fromJson(item.cast<String, dynamic>()))
            .toList();
      }
    } on ApiException {
      // Fall back to demo content for local showcase mode.
    } on Exception {
      // Fall back to demo content for local showcase mode.
    }

    return _seededNotifications();
  }

  Future<void> requestPermissions() {
    return Future<void>.delayed(const Duration(milliseconds: 100));
  }

  Future<void> markAllRead(List<SafetyNotification> notifications) async {
    for (final notification in notifications.where((item) => !item.isRead)) {
      final notificationId = int.tryParse(notification.id);
      if (notificationId == null) {
        continue;
      }
      try {
        await apiService.markNotificationRead(
          notificationId: notificationId.toString(),
        );
      } on Exception {
        // Keep UI responsive even if a single notification fails.
      }
    }
  }

  Map<String, dynamic> _extractMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.cast<String, dynamic>();
    }
    return <String, dynamic>{};
  }

  List<SafetyNotification> _seededNotifications() {
    final now = DateTime.now();
    return [
      SafetyNotification(
        id: 'alert-1',
        title: 'High footfall route detected',
        message: 'MG Road walkway is currently your safest evening option.',
        type: 'success',
        createdAt: now.subtract(const Duration(minutes: 18)),
        ctaLabel: 'View route',
      ),
      SafetyNotification(
        id: 'alert-2',
        title: 'Crowd alert near transit hub',
        message: 'Incident reports are rising near Shivaji Nagar bus stand.',
        type: 'warning',
        createdAt: now.subtract(const Duration(hours: 2)),
        ctaLabel: 'Open map',
      ),
      SafetyNotification(
        id: 'alert-3',
        title: 'Trusted contacts synced',
        message: 'Your top emergency circle has been updated for SOS fallback.',
        type: 'info',
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
    ];
  }
}
