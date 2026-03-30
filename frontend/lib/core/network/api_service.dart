import '../constants/api_endpoints.dart';
import 'api_client.dart';

class ApiService {
  ApiService({required this.client});

  final ApiClient client;

  Future<Map<String, dynamic>> triggerSos(Map<String, dynamic> payload) async {
    final response = await client.post(ApiEndpoints.sos, body: payload);
    return _asMap(response);
  }

  Future<Map<String, dynamic>> submitReport(
    Map<String, dynamic> payload,
  ) async {
    final response = await client.post(ApiEndpoints.report, body: payload);
    return _asMap(response);
  }

  Future<Map<String, dynamic>> fetchSafetyScore() async {
    final response = await client.get(ApiEndpoints.safetyScore);
    return _asMap(response);
  }

  Future<Map<String, dynamic>> saveContact(Map<String, dynamic> payload) async {
    final response = await client.post(ApiEndpoints.contacts, body: payload);
    return _asMap(response);
  }

  Future<List<Map<String, dynamic>>> fetchNotifications() async {
    final response = await client.get(ApiEndpoints.notifications);
    if (response is List) {
      return response
          .whereType<Map>()
          .map((item) => item.cast<String, dynamic>())
          .toList();
    }
    return <Map<String, dynamic>>[];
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
