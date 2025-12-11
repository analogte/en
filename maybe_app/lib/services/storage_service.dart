import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Service for handling local storage operations
class StorageService {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _tokenExpiresAtKey = 'token_expires_at';
  static const String _userKey = 'user';
  static const String _localeKey = 'locale';
  static const String _themeModeKey = 'theme_mode';
  static const String _deviceIdKey = 'device_id';

  final FlutterSecureStorage _secureStorage;
  SharedPreferences? _prefs;

  StorageService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ============ Secure Storage (Tokens) ============

  Future<void> saveTokens(AuthTokens tokens) async {
    await _secureStorage.write(key: _accessTokenKey, value: tokens.accessToken);
    await _secureStorage.write(key: _refreshTokenKey, value: tokens.refreshToken);
    if (tokens.expiresAt != null) {
      await _secureStorage.write(
        key: _tokenExpiresAtKey,
        value: tokens.expiresAt!.toIso8601String(),
      );
    }
  }

  Future<AuthTokens?> getTokens() async {
    final accessToken = await _secureStorage.read(key: _accessTokenKey);
    final refreshToken = await _secureStorage.read(key: _refreshTokenKey);
    final expiresAtStr = await _secureStorage.read(key: _tokenExpiresAtKey);

    if (accessToken == null || refreshToken == null) {
      return null;
    }

    return AuthTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAtStr != null ? DateTime.parse(expiresAtStr) : null,
    );
  }

  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _accessTokenKey);
  }

  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _refreshTokenKey);
  }

  Future<void> clearTokens() async {
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    await _secureStorage.delete(key: _tokenExpiresAtKey);
  }

  // ============ Device ID ============

  Future<void> saveDeviceId(String deviceId) async {
    await _secureStorage.write(key: _deviceIdKey, value: deviceId);
  }

  Future<String?> getDeviceId() async {
    return await _secureStorage.read(key: _deviceIdKey);
  }

  // ============ Shared Preferences (User Data) ============

  Future<void> saveUser(User user) async {
    await _prefs?.setString(_userKey, jsonEncode(user.toJson()));
  }

  User? getUser() {
    final userJson = _prefs?.getString(_userKey);
    if (userJson == null) return null;
    return User.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
  }

  Future<void> clearUser() async {
    await _prefs?.remove(_userKey);
  }

  // ============ App Settings ============

  Future<void> saveLocale(String locale) async {
    await _prefs?.setString(_localeKey, locale);
  }

  String? getLocale() {
    return _prefs?.getString(_localeKey);
  }

  Future<void> saveThemeMode(String themeMode) async {
    await _prefs?.setString(_themeModeKey, themeMode);
  }

  String? getThemeMode() {
    return _prefs?.getString(_themeModeKey);
  }

  // ============ Clear All ============

  Future<void> clearAll() async {
    await clearTokens();
    await clearUser();
  }
}
