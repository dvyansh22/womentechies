import 'package:flutter/material.dart';

import '../constants/strings.dart';

abstract final class AppConfig {
  static const String appName = AppStrings.appName;
  static const bool enableDemoMode = true;
  static const Duration splashDuration = Duration(milliseconds: 1500);
  static const Duration defaultSosCountdown = Duration(seconds: 5);
  static const ThemeMode defaultThemeMode = ThemeMode.system;
}
