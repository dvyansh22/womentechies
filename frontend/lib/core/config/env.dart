import 'package:flutter/foundation.dart';

abstract final class Env {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:5000/api';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:5000/api';
      default:
        return 'http://127.0.0.1:5000/api';
    }
  }

  static const Duration apiTimeout = Duration(seconds: 8);
}
