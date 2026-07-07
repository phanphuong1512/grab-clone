import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';

class AuthResult {
  const AuthResult({
    required this.accessToken,
    required this.refreshToken,
    this.userId,
  });

  final String accessToken;
  final String refreshToken;
  final String? userId;
}

/// Authentication service handling login, register, OTP, and token management
class AuthService {
  AuthService({
    required this.apiClient,
    required this.storage,
  });

  final ApiClient apiClient;
  final FlutterSecureStorage storage;

  static const _tokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userIdKey = 'user_id';

  /// Send OTP to phone number
  Future<void> sendOtp(String phoneNumber) async {
    await apiClient.post('/auth/send-otp', data: {
      'phone': phoneNumber,
    });
  }

  /// Verify OTP and receive tokens
  Future<AuthResult> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/verify-otp',
      data: {
        'phone': phoneNumber,
        'otp': otp,
      },
    );

    final data = response.data!;
    final result = AuthResult(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
      userId: data['userId'] as String?,
    );

    await _saveTokens(result);
    return result;
  }

  /// Register a new user
  Future<AuthResult> register({
    required String phoneNumber,
    required String fullName,
    String? email,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'phone': phoneNumber,
        'fullName': fullName,
        if (email != null) 'email': email,
      },
    );

    final data = response.data!;
    final result = AuthResult(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
      userId: data['userId'] as String?,
    );

    await _saveTokens(result);
    return result;
  }

  /// Login with phone and password (alternative to OTP)
  Future<AuthResult> loginWithPassword({
    required String phoneNumber,
    required String password,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'phone': phoneNumber,
        'password': password,
      },
    );

    final data = response.data!;
    final result = AuthResult(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
      userId: data['userId'] as String?,
    );

    await _saveTokens(result);
    return result;
  }

  /// Logout and clear tokens
  Future<void> logout() async {
    try {
      await apiClient.post('/auth/logout');
    } catch (_) {
      // Ignore logout API errors
    }
    await _clearTokens();
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await storage.read(key: _tokenKey);
    return token != null;
  }

  /// Get current access token
  Future<String?> getAccessToken() async {
    return storage.read(key: _tokenKey);
  }

  /// Get current user ID
  Future<String?> getUserId() async {
    return storage.read(key: _userIdKey);
  }

  Future<void> _saveTokens(AuthResult result) async {
    await storage.write(key: _tokenKey, value: result.accessToken);
    await storage.write(key: _refreshTokenKey, value: result.refreshToken);
    if (result.userId != null) {
      await storage.write(key: _userIdKey, value: result.userId);
    }
  }

  Future<void> _clearTokens() async {
    await storage.delete(key: _tokenKey);
    await storage.delete(key: _refreshTokenKey);
    await storage.delete(key: _userIdKey);
  }
}
