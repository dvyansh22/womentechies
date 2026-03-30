import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/models/incident_model.dart';

class IncidentRepository {
  IncidentRepository({
    required this.apiService,
    required this.storageService,
  });

  final ApiService apiService;
  final StorageService storageService;

  Future<IncidentModel> submitIncident(IncidentModel incident) async {
    final currentUser = await storageService.getCurrentUser();
    final userId = int.tryParse(currentUser?.id ?? '');

    try {
      final response = await apiService.submitReport({
        if (!incident.isAnonymous && userId != null) 'user_id': userId,
        'description': incident.description,
        'media': incident.attachments
            .map((attachment) => attachment.name)
            .toList(),
        'location': {
          'address': 'Mobile location capture',
          'lat': incident.latitude,
          'lng': incident.longitude,
        },
        'anonymous': incident.isAnonymous,
      });

      final data = _extractMap(response['data']);
      final incidentData = _extractMap(data['incident']);
      return incident.copyWith(
        id: incidentData['id']?.toString() ?? incident.id,
        status: 'submitted',
      );
    } on ApiException {
      return incident.copyWith(status: 'queued');
    } on Exception {
      return incident.copyWith(status: 'queued');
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
}
