import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';
import '../models/safety_score_model.dart';

class SafetyRepository {
  SafetyRepository({required this.apiService});

  final ApiService apiService;

  Future<SafetyScoreModel> fetchSafetyScore() async {
    try {
      final response = await apiService.fetchSafetyScore();
      if (response.isNotEmpty) {
        return SafetyScoreModel.fromJson(response);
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
}
