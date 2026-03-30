import '../constants/api_endpoints.dart';
import 'api_client.dart';

class ApiService {
  ApiService({required this.client});

  final ApiClient client;

  Future<Map<String, dynamic>> register(Map<String, dynamic> payload) async {
    final response = await client.post(ApiEndpoints.register, body: payload);
    return _asMap(response);
  }

  Future<Map<String, dynamic>> login(Map<String, dynamic> payload) async {
    final response = await client.post(ApiEndpoints.login, body: payload);
    return _asMap(response);
  }

  Future<Map<String, dynamic>> triggerSos(Map<String, dynamic> payload) async {
    final response = await client.post(ApiEndpoints.sos, body: payload);
    return _asMap(response);
  }

  Future<Map<String, dynamic>> submitReport(Map<String, dynamic> payload) async {
    final response = await client.post(ApiEndpoints.report, body: payload);
    return _asMap(response);
  }

  Future<Map<String, dynamic>> fetchSafetyScore({
    required double latitude,
    required double longitude,
  }) async {
    final response = await client.get(
      '${ApiEndpoints.safetyScore}?lat=$latitude&lng=$longitude',
    );
    return _asMap(response);
  }

  Future<Map<String, dynamic>> saveContact(Map<String, dynamic> payload) async {
    final response = await client.post(ApiEndpoints.contacts, body: payload);
    return _asMap(response);
  }

  Future<Map<String, dynamic>> deleteContact(int contactId) async {
    final response = await client.delete('${ApiEndpoints.contacts}/$contactId');
    return _asMap(response);
  }

  Future<Map<String, dynamic>> fetchNotifications({required int userId}) async {
    final response = await client.get('${ApiEndpoints.notifications}?user_id=$userId');
    return _asMap(response);
  }

  Future<Map<String, dynamic>> markNotificationRead({required String notificationId}) async {
    final response = await client.post('${ApiEndpoints.notifications}/$notificationId/read');
    return _asMap(response);
  }

  Map<String, dynamic> _asMap(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response;
    }
    if (response is Map) {
      return response.cast<String, dynamic>();
    }
    return <String, dynamic>{};
  }
}
