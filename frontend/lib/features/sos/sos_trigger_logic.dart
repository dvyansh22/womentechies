import '../../core/services/widget_service.dart';
import 'sos_controller.dart';

class SosTriggerLogic {
  SosTriggerLogic({required this.controller, required this.widgetService});

  final SosController controller;
  final WidgetService widgetService;

  Future<SosActionResult> triggerEmergency({
    required bool sendSmsFallback,
    bool launchedFromWidget = false,
  }) async {
    final result = await controller.activateSOS(
      sendSmsFallback: sendSmsFallback,
    );

    final widgetStatus = result.usedOfflineMode
        ? SosWidgetStatus.offlineMode
        : SosWidgetStatus.alertSent;

    await widgetService.saveStatus(
      widgetStatus,
      detail: launchedFromWidget ? result.message : widgetStatus.detail,
    );

    return result;
  }

  Future<void> resetWidgetStatus() {
    return widgetService.saveStatus(SosWidgetStatus.safe);
  }
}
