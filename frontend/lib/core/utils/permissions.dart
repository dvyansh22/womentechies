class PermissionUtils {
  static Future<bool> ensureLocationPermission() async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return true;
  }

  static Future<bool> ensureNotificationPermission() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return true;
  }

  static Future<bool> ensureMediaPermission() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return true;
  }
}
