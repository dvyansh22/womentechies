import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/config/env.dart';
import 'core/network/api_client.dart';
import 'core/network/api_service.dart';
import 'core/services/deep_link_handler.dart';
import 'core/services/location_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/sms_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/widget_service.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/safety_repository.dart';
import 'data/repositories/sos_repository.dart';
import 'features/auth/auth_controller.dart';
import 'features/notifications/notification_controller.dart';
import 'features/sos/sos_controller.dart';
import 'features/sos/sos_trigger_logic.dart';
import 'routes/app_routes.dart';
import 'state/providers/auth_provider.dart';
import 'state/providers/map_provider.dart';
import 'state/providers/notification_provider.dart';
import 'state/providers/sos_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storageService = StorageService.instance;
  await storageService.initialize();

  final widgetService = WidgetService();
  await widgetService.initialize();
  final initialWidgetUri = await widgetService.getInitialLaunchUri();

  runApp(
    SurakshaApp(
      widgetService: widgetService,
      initialWidgetUri: initialWidgetUri,
    ),
  );
}

class SurakshaApp extends StatefulWidget {
  const SurakshaApp({super.key, this.widgetService, this.initialWidgetUri});

  final WidgetService? widgetService;
  final Uri? initialWidgetUri;

  @override
  State<SurakshaApp> createState() => _SurakshaAppState();
}

class _SurakshaAppState extends State<SurakshaApp> {
  late final StorageService _storageService = StorageService.instance;
  late final WidgetService _widgetService =
      widget.widgetService ?? WidgetService.mock();
  late final ApiService _apiService = ApiService(
    client: ApiClient(baseUrl: Env.baseUrl),
  );
  late final SosController _sosController = SosController(
    repository: SosRepository(apiService: _apiService),
    locationService: LocationService(),
    smsService: SmsService(),
    storageService: _storageService,
  );
  late final SosProvider _sosProvider = SosProvider(
    logic: SosTriggerLogic(
      controller: _sosController,
      widgetService: _widgetService,
    ),
  );
  late final AuthProvider _authProvider = AuthProvider(
    controller: AuthController(
      repository: AuthRepository(
        storageService: _storageService,
        apiService: _apiService,
      ),
    ),
  );
  late final MapProvider _mapProvider = MapProvider(
    repository: SafetyRepository(
      apiService: _apiService,
      locationService: LocationService(),
    ),
  );
  late final NotificationProvider _notificationProvider = NotificationProvider(
    controller: NotificationController(
      service: NotificationService(
        apiService: _apiService,
        storageService: _storageService,
      ),
    ),
  );
  final DeepLinkHandler _deepLinkHandler = DeepLinkHandler();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _deepLinkHandler.initialize(
      launchStream: _widgetService.widgetLaunches,
      onUri: _handleIncomingUri,
    );

    if (widget.initialWidgetUri != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sosProvider.triggerEmergency(launchedFromWidget: true);
      });
    }
  }

  @override
  void dispose() {
    _deepLinkHandler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider<SosProvider>.value(value: _sosProvider),
        ChangeNotifierProvider<MapProvider>.value(value: _mapProvider),
        ChangeNotifierProvider<NotificationProvider>.value(
          value: _notificationProvider,
        ),
      ],
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: _storageService.themeModeNotifier,
        builder: (context, themeMode, _) {
          return MaterialApp(
            navigatorKey: _navigatorKey,
            debugShowCheckedModeBanner: false,
            title: AppConfig.appName,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            initialRoute: _resolveInitialRoute(widget.initialWidgetUri),
            onGenerateRoute: AppRoutes.generateRoute,
          );
        },
      ),
    );
  }

  String _resolveInitialRoute(Uri? uri) {
    if (uri != null && _deepLinkHandler.isSosUri(uri)) {
      return AppRoutes.sos;
    }
    return AppRoutes.splash;
  }

  Future<void> _handleIncomingUri(Uri uri) async {
    if (!_deepLinkHandler.isSosUri(uri)) {
      return;
    }

    _navigatorKey.currentState?.pushNamed(AppRoutes.sos);
    await _sosProvider.triggerEmergency(launchedFromWidget: true);
  }
}
