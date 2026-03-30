import 'dart:async';
import 'dart:math' as math;

import '../utils/permissions.dart';

class UserLocation {
  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.label,
    required this.capturedAt,
  });

  final double latitude;
  final double longitude;
  final String label;
  final DateTime capturedAt;

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'label': label,
      'capturedAt': capturedAt.toIso8601String(),
    };
  }
}

class LocationService {
  Future<UserLocation> getCurrentLocation() async {
    final granted = await PermissionUtils.ensureLocationPermission();
    if (!granted) {
      throw Exception('Location permission denied.');
    }

    await Future<void>.delayed(const Duration(milliseconds: 250));
    return UserLocation(
      latitude: 12.9716,
      longitude: 77.5946,
      label: 'Bengaluru Central',
      capturedAt: DateTime.now(),
    );
  }

  Stream<UserLocation> watchLocation({
    Duration interval = const Duration(seconds: 2),
  }) async* {
    final granted = await PermissionUtils.ensureLocationPermission();
    if (!granted) {
      throw Exception('Location permission denied.');
    }

    const baseLatitude = 12.9716;
    const baseLongitude = 77.5946;
    var tick = 0;

    while (true) {
      await Future<void>.delayed(interval);
      final latitude = baseLatitude + (math.sin(tick / 3) * 0.0018);
      final longitude = baseLongitude + (math.cos(tick / 3) * 0.0016);
      yield UserLocation(
        latitude: latitude,
        longitude: longitude,
        label: 'Live safe route',
        capturedAt: DateTime.now(),
      );
      tick++;
    }
  }
}
