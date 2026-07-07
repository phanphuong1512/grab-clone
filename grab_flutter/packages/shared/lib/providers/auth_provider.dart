import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';

/// Auth state representing the current authentication status
sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  const Authenticated({required this.user});
  final User user;
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class AuthError extends AuthState {
  const AuthError({required this.message});
  final String message;
}

/// Auth state notifier managing authentication lifecycle
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier({required this.authService, required this.apiClient})
      : super(const AuthInitial()) {
    _checkAuthStatus();
  }

  final AuthService authService;
  final ApiClient apiClient;

  Future<void> _checkAuthStatus() async {
    state = const AuthLoading();
    final isLoggedIn = await authService.isLoggedIn();
    if (isLoggedIn) {
      try {
        final response = await apiClient.get<Map<String, dynamic>>('/auth/me');
        final user = User.fromJson(response.data!);
        state = Authenticated(user: user);
      } catch (e) {
        state = const Unauthenticated();
      }
    } else {
      state = const Unauthenticated();
    }
  }

  Future<void> sendOtp(String phoneNumber) async {
    state = const AuthLoading();
    try {
      await authService.sendOtp(phoneNumber);
    } catch (e) {
      state = AuthError(message: e.toString());
    }
  }

  Future<void> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    state = const AuthLoading();
    try {
      await authService.verifyOtp(phoneNumber: phoneNumber, otp: otp);
      await _checkAuthStatus();
    } catch (e) {
      state = AuthError(message: 'Invalid OTP. Please try again.');
    }
  }

  Future<void> register({
    required String phoneNumber,
    required String fullName,
    String? email,
  }) async {
    state = const AuthLoading();
    try {
      await authService.register(
        phoneNumber: phoneNumber,
        fullName: fullName,
        email: email,
      );
      await _checkAuthStatus();
    } catch (e) {
      state = AuthError(message: e.toString());
    }
  }

  Future<void> logout() async {
    await authService.logout();
    state = const Unauthenticated();
  }
}

// Providers
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    baseUrl: 'http://localhost:3000/api/v1',
    storage: ref.watch(secureStorageProvider),
  );
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    apiClient: ref.watch(apiClientProvider),
    storage: ref.watch(secureStorageProvider),
  );
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    authService: ref.watch(authServiceProvider),
    apiClient: ref.watch(apiClientProvider),
  );
});
