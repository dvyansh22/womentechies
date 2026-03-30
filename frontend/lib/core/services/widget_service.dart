import 'package:home_widget/home_widget.dart';

enum SosWidgetStatus { safe, alertSent, offlineMode }

extension SosWidgetStatusLabel on SosWidgetStatus {
  String get label {
    switch (this) {
      case SosWidgetStatus.alertSent:
        return 'Alert Sent';
      case SosWidgetStatus.offlineMode:
        return 'Offline Mode';
      case SosWidgetStatus.safe:
        return 'Safe';
    }
  }

  String get detail {
    switch (this) {
      case SosWidgetStatus.alertSent:
        return 'Emergency signal delivered';
      case SosWidgetStatus.offlineMode:
        return 'SMS fallback is active';
      case SosWidgetStatus.safe:
        return 'Ready for instant help';
    }
  }
}

class WidgetService {
  WidgetService({bool platformEnabled = true})
    : _platformEnabled = platformEnabled;

  factory WidgetService.mock() {
    return WidgetService(platformEnabled: false);
  }

  static const String appGroupId = 'group.com.suraksha.app';
  static const String widgetName = 'SurakshaWidget';
  static const String sosStatusKey = 'sos_status';
  static const String sosDetailKey = 'sos_detail';
  static const String sosUpdatedAtKey = 'sos_updated_at';

  final bool _platformEnabled;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    if (!_platformEnabled) {
      _isInitialized = true;
      return;
    }

    await HomeWidget.setAppGroupId(appGroupId);
    _isInitialized = true;

    final savedStatus = await HomeWidget.getWidgetData<String>(
      sosStatusKey,
      defaultValue: SosWidgetStatus.safe.label,
    );
    if (savedStatus == null || savedStatus.isEmpty) {
      await saveStatus(SosWidgetStatus.safe);
    }
  }

  Future<void> saveStatus(SosWidgetStatus status, {String? detail}) async {
    if (!_platformEnabled) {
      return;
    }

    await HomeWidget.saveWidgetData<String>(sosStatusKey, status.label);
    await HomeWidget.saveWidgetData<String>(
      sosDetailKey,
      detail ?? status.detail,
    );
    await HomeWidget.saveWidgetData<String>(
      sosUpdatedAtKey,
      DateTime.now().toIso8601String(),
    );
    await updateWidget();
  }

  Future<void> updateWidget() {
    if (!_platformEnabled) {
      return Future<void>.value();
    }

    return HomeWidget.updateWidget(name: widgetName, iOSName: widgetName);
  }

  Future<Uri?> getInitialLaunchUri() {
    if (!_platformEnabled) {
      return Future<Uri?>.value();
    }

    return HomeWidget.initiallyLaunchedFromHomeWidget();
  }

  Stream<Uri?> get widgetLaunches =>
      _platformEnabled ? HomeWidget.widgetClicked : const Stream<Uri?>.empty();
}
