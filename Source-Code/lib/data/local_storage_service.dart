import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../models/tracker_record.dart';

class LocalStorageService {
  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  List<TrackerRecord>? loadRecords() {
    final raw = _prefs.getString(AppConstants.recordsStorageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(TrackerRecord.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveRecords(List<TrackerRecord> records) async {
    final encoded = jsonEncode(records.map((r) => r.toJson()).toList());
    await _prefs.setString(AppConstants.recordsStorageKey, encoded);
  }

  Set<String> loadCheckedResponsibilities() {
    final list = _prefs.getStringList(AppConstants.checkedRespStorageKey);
    return list?.toSet() ?? <String>{};
  }

  Future<void> saveCheckedResponsibilities(Set<String> ids) async {
    await _prefs.setStringList(
      AppConstants.checkedRespStorageKey,
      ids.toList(),
    );
  }

  Set<String> loadBookmarks() {
    final list = _prefs.getStringList(AppConstants.bookmarksStorageKey);
    return list?.toSet() ?? <String>{};
  }

  Future<void> saveBookmarks(Set<String> ids) async {
    await _prefs.setStringList(AppConstants.bookmarksStorageKey, ids.toList());
  }

  ThemeMode loadThemeMode() {
    final raw = _prefs.getString(AppConstants.themeModeStorageKey);
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _prefs.setString(AppConstants.themeModeStorageKey, mode.name);
  }

  String? loadRememberedEmail() {
    if (!(_prefs.getBool(AppConstants.rememberMeStorageKey) ?? false)) {
      return null;
    }
    final email = _prefs.getString(AppConstants.authEmailStorageKey);
    return (email == null || email.isEmpty) ? null : email;
  }

  Future<void> saveSession({
    required String email,
    required bool rememberMe,
  }) async {
    await _prefs.setBool(AppConstants.rememberMeStorageKey, rememberMe);
    if (rememberMe) {
      await _prefs.setString(AppConstants.authEmailStorageKey, email);
    } else {
      await _prefs.remove(AppConstants.authEmailStorageKey);
    }
  }

  Future<void> clearSession() async {
    await _prefs.remove(AppConstants.authEmailStorageKey);
    await _prefs.remove(AppConstants.rememberMeStorageKey);
  }

  Future<void> clearAll() async {
    await _prefs.remove(AppConstants.recordsStorageKey);
    await _prefs.remove(AppConstants.checkedRespStorageKey);
    await _prefs.remove(AppConstants.bookmarksStorageKey);
    await _prefs.remove(AppConstants.themeModeStorageKey);
    await clearSession();
  }
}
