import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';
import '../../core/services/location_service.dart';
import '../models/safety_score_model.dart';

class SafetyRepository {
  SafetyRepository({
    required this.apiService,
    required this.locationService,
  });

  final ApiService apiService;
  final LocationService locationService;

  Future<SafetyScoreModel> fetchSafetyScore() async {
    try {
      final location = await locationService.getCurrentLocation();
      final response = await apiService.fetchSafetyScore(
        latitude: location.latitude,
        longitude: location.longitude,
      );
      final data = _extractMap(response['data']);
      if (data.isNotEmpty) {
        return SafetyScoreModel.fromJson({
          'zoneName': location.label,
          'score': data['score'],
          'riskLevel': data['risk_level'] ?? data['riskLevel'],
          'updatedAt': data['time'] ?? data['timestamp'],
          'tips': _tipsForRisk((data['risk_level'] ?? data['riskLevel']).toString()),
        });
      }
    } on ApiException {
      // Demo-mode fallback.
    } on Exception {
      // Demo-mode fallback.
    }

    return SafetyScoreModel(
      zoneName: 'Bengaluru Central',
      score: 82,
      riskLevel: 'Steady',
      tips: const [
        'Use the main avenue after sunset for better visibility.',
        'Keep quick SOS enabled during transit.',
        'Share your ETA with at least one trusted contact.',
      ],
      updatedAt: DateTime.now(),
    );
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

  List<String> _tipsForRisk(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'critical':
        return const [
          'Avoid isolated stretches and choose a safer alternate route.',
          'Share live location with a trusted contact immediately.',
          'Keep SOS ready and stay in well-lit public areas.',
        ];
      case 'high':
        return const [
          'Stay alert and prefer crowded, well-lit roads.',
          'Avoid stopping in low-visibility areas.',
          'Let a trusted contact know your ETA.',
        ];
      default:
        return const [
          'Stay on well-lit roads where possible.',
          'Keep your phone charged and location enabled.',
          'Use SOS quickly if you feel unsafe.',
        ];
    }
  }
}
