import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static SharedPreferences? _preferences;

  // Initialize
  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  // Save string
  static Future<bool> saveString(String key, String value) async {
    return await _preferences?.setString(key, value) ?? false;
  }

  // Get string
  static String? getString(String key, {String? defaultValue}) {
    return _preferences?.getString(key) ?? defaultValue;
  }

  // Save int
  static Future<bool> saveInt(String key, int value) async {
    return await _preferences?.setInt(key, value) ?? false;
  }

  // Get int
  static int? getInt(String key, {int? defaultValue}) {
    return _preferences?.getInt(key) ?? defaultValue;
  }

  // Save double
  static Future<bool> saveDouble(String key, double value) async {
    return await _preferences?.setDouble(key, value) ?? false;
  }

  // Get double
  static double? getDouble(String key, {double? defaultValue}) {
    return _preferences?.getDouble(key) ?? defaultValue;
  }

  // Save bool
  static Future<bool> saveBool(String key, bool value) async {
    return await _preferences?.setBool(key, value) ?? false;
  }

  // Get bool
  static bool? getBool(String key, {bool? defaultValue}) {
    return _preferences?.getBool(key) ?? defaultValue;
  }

  // Save list of strings
  static Future<bool> saveStringList(String key, List<String> value) async {
    return await _preferences?.setStringList(key, value) ?? false;
  }

  // Get list of strings
  static List<String>? getStringList(String key) {
    return _preferences?.getStringList(key);
  }

  // Remove key
  static Future<bool> remove(String key) async {
    return await _preferences?.remove(key) ?? false;
  }

  // Clear all
  static Future<bool> clear() async {
    return await _preferences?.clear() ?? false;
  }

  // Check if key exists
  static bool containsKey(String key) {
    return _preferences?.containsKey(key) ?? false;
  }

  // Get all keys
  static Set<String>? getKeys() {
    return _preferences?.getKeys();
  }

  // Storage keys
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyUserName = 'user_name';
  static const String keyThemeMode = 'theme_mode';
  static const String keyLanguage = 'language';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyFirstLaunch = 'first_launch';
}

// Preference Manager (Wrapper)
class PreferenceManager {
  // User session
  static Future<void> setLoggedIn(bool value) async {
    await StorageService.saveBool(StorageService.keyIsLoggedIn, value);
  }

  static bool isLoggedIn() {
    return StorageService.getBool(StorageService.keyIsLoggedIn) ?? false;
  }

  static Future<void> setUserId(String userId) async {
    await StorageService.saveString(StorageService.keyUserId, userId);
  }

  static String? getUserId() {
    return StorageService.getString(StorageService.keyUserId);
  }

  static Future<void> setUserEmail(String email) async {
    await StorageService.saveString(StorageService.keyUserEmail, email);
  }

  static String? getUserEmail() {
    return StorageService.getString(StorageService.keyUserEmail);
  }

  static Future<void> setUserName(String name) async {
    await StorageService.saveString(StorageService.keyUserName, name);
  }

  static String? getUserName() {
    return StorageService.getString(StorageService.keyUserName);
  }

  // App settings
  static Future<void> setThemeMode(String mode) async {
    await StorageService.saveString(StorageService.keyThemeMode, mode);
  }

  static String getThemeMode() {
    return StorageService.getString(
      StorageService.keyThemeMode,
      defaultValue: 'light',
    )!;
  }

  static Future<void> setNotificationsEnabled(bool enabled) async {
    await StorageService.saveBool(
      StorageService.keyNotificationsEnabled,
      enabled,
    );
  }

  static bool getNotificationsEnabled() {
    return StorageService.getBool(
      StorageService.keyNotificationsEnabled,
      defaultValue: true,
    )!;
  }

  static Future<void> setFirstLaunch(bool isFirst) async {
    await StorageService.saveBool(StorageService.keyFirstLaunch, isFirst);
  }

  static bool isFirstLaunch() {
    return StorageService.getBool(
      StorageService.keyFirstLaunch,
      defaultValue: true,
    )!;
  }

  // Clear all user data
  static Future<void> clearUserData() async {
    await StorageService.remove(StorageService.keyIsLoggedIn);
    await StorageService.remove(StorageService.keyUserId);
    await StorageService.remove(StorageService.keyUserEmail);
    await StorageService.remove(StorageService.keyUserName);
  }
}