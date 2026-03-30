import '../../core/services/location_service.dart';
import '../../data/models/incident_model.dart';
import '../../data/repositories/incident_repository.dart';

class ReportController {
  ReportController({required this.repository, required this.locationService});

  final IncidentRepository repository;
  final LocationService locationService;

  Future<IncidentModel> submitReport({
    required String category,
    required String description,
    required bool anonymous,
    required List<EvidenceAttachment> attachments,
  }) async {
    final location = await locationService.getCurrentLocation();
    final incident = IncidentModel(
      id: 'incident-${DateTime.now().microsecondsSinceEpoch}',
      category: category,
      description: description,
      attachments: attachments,
      isAnonymous: anonymous,
      createdAt: DateTime.now(),
      latitude: location.latitude,
      longitude: location.longitude,
    );

    return repository.submitIncident(incident);
  }
}
