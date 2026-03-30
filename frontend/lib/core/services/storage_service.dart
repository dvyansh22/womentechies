import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/contact_model.dart';
import '../../data/models/user_model.dart';
import '../config/app_config.dart';

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  static const String notificationPreferenceKey = 'notifications_enabled';
  static const String privacyModeKey = 'privacy_mode';
  static const String anonymousReportsKey = 'anonymous_reports';
  static const String liveTrackingShareKey = 'live_tracking_share';

  static const String _themeModeKey = 'theme_mode';
  static const String _userKey = 'current_user';
  static const String _contactsKey = 'trusted_contacts';

  SharedPreferences? _prefs;
  final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier<ThemeMode>(
    AppConfig.defaultThemeMode,
  );

  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
    themeModeNotifier.value = _deserializeThemeMode(
      _prefs?.getString(_themeModeKey),
    );
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await _ensurePrefs();
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveCurrentUser(UserModel user) async {
    final prefs = await _ensurePrefs();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<void> clearCurrentUser() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(_userKey);
  }

  Future<List<ContactModel>> getTrustedContacts() async {
    final prefs = await _ensurePrefs();
    final storageKey = await _resolveContactsKey(prefs);
    final rawContacts = prefs.getStringList(storageKey) ?? <String>[];
    return rawContacts
        .map(
          (item) =>
              ContactModel.fromJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> saveTrustedContacts(List<ContactModel> contacts) async {
    final prefs = await _ensurePrefs();
    final storageKey = await _resolveContactsKey(prefs);
    final serialized = contacts
        .map((contact) => jsonEncode(contact.toJson()))
        .toList();
    await prefs.setStringList(storageKey, serialized);
  }

  Future<bool> getBoolPreference(
    String key, {
    required bool defaultValue,
  }) async {
    final prefs = await _ensurePrefs();
    return prefs.getBool(key) ?? defaultValue;
  }

  Future<void> setBoolPreference(String key, bool value) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool(key, value);
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    final prefs = await _ensurePrefs();
    themeModeNotifier.value = mode;
    await prefs.setString(_themeModeKey, mode.name);
  }

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<String> _resolveContactsKey(SharedPreferences prefs) async {
    final currentUser = await getCurrentUser();
    final userId = currentUser?.id;
    if (userId == null || userId.isEmpty) {
      return _contactsKey;
    }

    final scopedKey = '$_contactsKey:$userId';
    final hasScopedContacts = prefs.containsKey(scopedKey);
    final hasLegacyContacts = prefs.containsKey(_contactsKey);
    if (!hasScopedContacts && hasLegacyContacts) {
      final legacyContacts = prefs.getStringList(_contactsKey);
      if (legacyContacts != null && legacyContacts.isNotEmpty) {
        await prefs.setStringList(scopedKey, legacyContacts);
      }
      await prefs.remove(_contactsKey);
    }

    return scopedKey;
  }

  ThemeMode _deserializeThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return AppConfig.defaultThemeMode;
    }
  }
}
