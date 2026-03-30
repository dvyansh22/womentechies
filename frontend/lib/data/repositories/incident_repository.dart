import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';
import '../models/incident_model.dart';

class IncidentRepository {
  IncidentRepository({required this.apiService});

  final ApiService apiService;

  Future<IncidentModel> submitIncident(IncidentModel incident) async {
    try {
      final response = await apiService.submitReport(incident.toJson());
      return incident.copyWith(
        id: response['id']?.toString() ?? incident.id,
        status: response['status']?.toString() ?? 'submitted',
      );
    } on ApiException {
      return incident.copyWith(status: 'queued');
    } on Exception {
      return incident.copyWith(status: 'queued');
    }
  }
}
