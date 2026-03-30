import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';
import '../../core/services/location_service.dart';
import '../../features/sos/sos_trigger_logic.dart';

class SosProvider extends ChangeNotifier {
  SosProvider({required this.logic});

  final SosTriggerLogic logic;

  bool _isLoading = false;
  bool _countdownEnabled = true;
  bool _sendSmsFallback = true;
  int _countdownSeconds = AppConfig.defaultSosCountdown.inSeconds;
  int _remainingSeconds = 0;
  bool _cancelRequested = false;
  String? _statusMessage;
  String? _errorMessage;
  UserLocation? _lastLocation;

  bool get isLoading => _isLoading;
  bool get countdownEnabled => _countdownEnabled;
  bool get sendSmsFallback => _sendSmsFallback;
  int get countdownSeconds => _countdownSeconds;
  int get remainingSeconds => _remainingSeconds;
  bool get isCountingDown => _remainingSeconds > 0;
  String? get statusMessage => _statusMessage;
  String? get errorMessage => _errorMessage;
  UserLocation? get lastLocation => _lastLocation;

  void toggleCountdown(bool value) {
    _countdownEnabled = value;
    notifyListeners();
  }

  void toggleSmsFallback(bool value) {
    _sendSmsFallback = value;
    notifyListeners();
  }

  void setCountdownSeconds(int value) {
    _countdownSeconds = value;
    notifyListeners();
  }

  void cancelPendingTrigger() {
    _cancelRequested = true;
  }

  Future<bool> triggerEmergency({bool launchedFromWidget = false}) async {
    _errorMessage = null;
    _statusMessage = null;
    _cancelRequested = false;

    if (_countdownEnabled) {
      _remainingSeconds = _countdownSeconds;
      notifyListeners();

      while (_remainingSeconds > 0) {
        await Future<void>.delayed(const Duration(seconds: 1));
        if (_cancelRequested) {
          _remainingSeconds = 0;
          _statusMessage = 'SOS countdown cancelled.';
          notifyListeners();
          return false;
        }
        _remainingSeconds -= 1;
        notifyListeners();
      }
    }

    _isLoading = true;
    notifyListeners();

    try {
      final result = await logic.triggerEmergency(
        sendSmsFallback: _sendSmsFallback,
        launchedFromWidget: launchedFromWidget,
      );
      _lastLocation = result.location;
      _statusMessage = result.message;
      return true;
    } catch (_) {
      _errorMessage =
          'Unable to trigger SOS right now. Please try again in a moment.';
      return false;
    } finally {
      _isLoading = false;
      _remainingSeconds = 0;
      notifyListeners();
    }
  }

  Future<void> markSafe() async {
    await logic.resetWidgetStatus();
    _statusMessage = 'Status reset to Safe.';
    _errorMessage = null;
    notifyListeners();
  }
}
