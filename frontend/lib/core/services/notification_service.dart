import '../network/api_client.dart';
import '../network/api_service.dart';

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
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] == true,
      ctaLabel: json['ctaLabel']?.toString(),
    );
  }
}

class NotificationService {
  NotificationService({required this.apiService});

  final ApiService apiService;

  Future<List<SafetyNotification>> fetchNotifications() async {
    try {
      final response = await apiService.fetchNotifications();
      if (response.isNotEmpty) {
        return response.map(SafetyNotification.fromJson).toList();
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
