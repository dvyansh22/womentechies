import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/config/env.dart';
import 'core/network/api_client.dart';
import 'core/network/api_service.dart';
import 'core/services/location_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/sms_service.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/safety_repository.dart';
import 'data/repositories/sos_repository.dart';
import 'features/auth/auth_controller.dart';
import 'features/notifications/notification_controller.dart';
import 'features/sos/sos_controller.dart';
import 'routes/app_routes.dart';
import 'state/providers/auth_provider.dart';
import 'state/providers/map_provider.dart';
import 'state/providers/notification_provider.dart';
import 'state/providers/sos_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.instance.initialize();
  runApp(const SurakshaApp());
}

class SurakshaApp extends StatelessWidget {
  const SurakshaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storageService = StorageService.instance;
    final apiService = ApiService(client: ApiClient(baseUrl: Env.baseUrl));

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            controller: AuthController(
              repository: AuthRepository(storageService: storageService),
            ),
          ),
        ),
        ChangeNotifierProvider<SosProvider>(
          create: (_) => SosProvider(
            controller: SosController(
              repository: SosRepository(apiService: apiService),
              locationService: LocationService(),
              smsService: SmsService(),
              storageService: storageService,
            ),
          ),
        ),
        ChangeNotifierProvider<MapProvider>(
          create: (_) =>
              MapProvider(repository: SafetyRepository(apiService: apiService)),
        ),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(
            controller: NotificationController(
              service: NotificationService(apiService: apiService),
            ),
          ),
        ),
      ],
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: storageService.themeModeNotifier,
        builder: (context, themeMode, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: AppConfig.appName,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRoutes.generateRoute,
          );
        },
      ),
    );
  }
}
