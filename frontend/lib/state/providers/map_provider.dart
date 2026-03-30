import 'package:flutter/foundation.dart';

import '../../data/models/safety_score_model.dart';
import '../../data/repositories/safety_repository.dart';

class MapHotspot {
  const MapHotspot({
    required this.title,
    required this.subtitle,
    required this.riskScore,
    required this.latitude,
    required this.longitude,
  });

  final String title;
  final String subtitle;
  final double riskScore;
  final double latitude;
  final double longitude;
}

class SafeRouteSuggestion {
  const SafeRouteSuggestion({
    required this.title,
    required this.summary,
    required this.eta,
    required this.safetyScore,
    required this.checkpoints,
  });

  final String title;
  final String summary;
  final String eta;
  final double safetyScore;
  final List<String> checkpoints;
}

class MapProvider extends ChangeNotifier {
  MapProvider({required this.repository});

  final SafetyRepository repository;

  bool _isLoading = false;
  String? _errorMessage;
  SafetyScoreModel? _safetyScore;
  List<MapHotspot> _hotspots = const <MapHotspot>[];
  SafeRouteSuggestion? _routeSuggestion;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  SafetyScoreModel? get safetyScore => _safetyScore;
  List<MapHotspot> get hotspots => _hotspots;
  SafeRouteSuggestion? get routeSuggestion => _routeSuggestion;

  Future<void> loadMapData({bool forceRefresh = false}) async {
    if (_isLoading || (!forceRefresh && _safetyScore != null)) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _safetyScore = await repository.fetchSafetyScore();
      _hotspots = const [
        MapHotspot(
          title: 'MG Road Corridor',
          subtitle: 'Well lit, active retail stretch',
          riskScore: 88,
          latitude: 12.9751,
          longitude: 77.6057,
        ),
        MapHotspot(
          title: 'Shivaji Nagar Transit',
          subtitle: 'Recent crowding and incident spikes',
          riskScore: 54,
          latitude: 12.9866,
          longitude: 77.6031,
        ),
        MapHotspot(
          title: 'Indiranagar Link Road',
          subtitle: 'Safer after 7 PM via the metro-facing lane',
          riskScore: 73,
          latitude: 12.9784,
          longitude: 77.6408,
        ),
      ];
      _routeSuggestion = const SafeRouteSuggestion(
        title: 'Start safer commute',
        summary:
            'Choose the metro-facing avenue and stay on verified footfall.',
        eta: '18 mins',
        safetyScore: 86,
        checkpoints: [
          'Metro gate security',
          'Main boulevard lighting',
          '24/7 pharmacy on route',
        ],
      );
    } catch (_) {
      _errorMessage = 'Unable to load map data.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
