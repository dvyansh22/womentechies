import 'package:flutter/material.dart';

import '../features/auth/login_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/home/home_screen.dart';
import '../features/reporting/report_screen.dart';
import '../features/sos/sos_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/tracking/live_tracking_screen.dart';
import '../features/trusted_contacts/add_contact_screen.dart';
import '../features/trusted_contacts/contacts_screen.dart';

abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String map = '/map';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String sos = '/sos';
  static const String report = '/report';
  static const String contacts = '/contacts';
  static const String addContact = '/contacts/add';
  static const String liveTracking = '/tracking';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _buildRoute(const SplashScreen(), settings);
      case login:
        return _buildRoute(const LoginScreen(), settings);
      case signup:
        return _buildRoute(const SignupScreen(), settings);
      case home:
        return _buildRoute(const HomeScreen(initialIndex: 0), settings);
      case map:
        return _buildRoute(const HomeScreen(initialIndex: 1), settings);
      case notifications:
        return _buildRoute(const HomeScreen(initialIndex: 2), settings);
      case profile:
        return _buildRoute(const HomeScreen(initialIndex: 3), settings);
      case sos:
        return _buildRoute(const SosScreen(), settings);
      case report:
        return _buildRoute(const ReportScreen(), settings);
      case contacts:
        return _buildRoute(const ContactsScreen(), settings);
      case addContact:
        return _buildRoute(const AddContactScreen(), settings);
      case liveTracking:
        return _buildRoute(const LiveTrackingScreen(), settings);
      default:
        return _buildRoute(const SplashScreen(), settings);
    }
  }

  static PageRouteBuilder<dynamic> _buildRoute(
    Widget child,
    RouteSettings settings,
  ) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 180),
    );
  }
}
