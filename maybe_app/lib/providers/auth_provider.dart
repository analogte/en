import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/services.dart';

enum AuthStatus {
  initial,
  authenticated,
  unauthenticated,
  loading,
}

/// Provider for authentication state management
class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;
  final StorageService _storageService;

  AuthStatus _status = AuthStatus.initial;
  User? _user;
  String? _error;

  AuthProvider({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  AuthStatus get status => _status;
  User? get user => _user;
  String? get error => _error;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  /// Check if user is already logged in
  Future<void> checkAuthStatus() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final tokens = await _storageService.getTokens();
      if (tokens != null && !tokens.isExpired) {
        _user = _storageService.getUser();
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  /// Login with email and password
  Future<bool> login({
    required String email,
    required String password,
    String? otpCode,
  }) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final device = await _getDeviceInfo();
      final response = await _apiService.login(
        email: email,
        password: password,
        device: device,
        otpCode: otpCode,
      );

      await _handleAuthResponse(response);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _parseError(e);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  /// Register a new account
  Future<bool> signup({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final device = await _getDeviceInfo();
      final response = await _apiService.signup(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        device: device,
      );

      await _handleAuthResponse(response);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _parseError(e);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    await _storageService.clearAll();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> _handleAuthResponse(Map<String, dynamic> response) async {
    // Save tokens
    final tokens = AuthTokens.fromJson(response);
    await _storageService.saveTokens(tokens);

    // Save user
    if (response['user'] != null) {
      _user = User.fromJson(response['user'] as Map<String, dynamic>);
      await _storageService.saveUser(_user!);
    }
  }

  Future<Map<String, dynamic>> _getDeviceInfo() async {
    // Get or generate device ID
    String? deviceId = await _storageService.getDeviceId();
    if (deviceId == null) {
      deviceId = _generateDeviceId();
      await _storageService.saveDeviceId(deviceId);
    }

    String deviceType = 'unknown';
    String osVersion = 'unknown';
    String deviceName = 'Maybe App';

    if (!kIsWeb) {
      if (Platform.isAndroid) {
        deviceType = 'android';
        osVersion = 'Android';
      } else if (Platform.isIOS) {
        deviceType = 'ios';
        osVersion = 'iOS';
      }
    }

    return {
      'device_id': deviceId,
      'device_name': deviceName,
      'device_type': deviceType,
      'os_version': osVersion,
      'app_version': '1.0.0',
    };
  }

  String _generateDeviceId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        (1000 + (DateTime.now().microsecond % 9000)).toString();
  }

  String _parseError(dynamic e) {
    if (e is Exception) {
      return e.toString().replaceAll('Exception: ', '');
    }
    return 'An unexpected error occurred';
  }
}
