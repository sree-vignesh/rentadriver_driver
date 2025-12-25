import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentadriver_companion/core/storage/secure_storage.dart';

/// Auth state enum
enum AuthState {
  initial,
  authenticated,
  unauthenticated,
}

/// Auth state notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final SecureStorage _secureStorage;

  AuthNotifier(this._secureStorage) : super(AuthState.initial);

  /// Check if user is authenticated
  Future<void> checkAuthStatus() async {
    final token = await _secureStorage.getToken();
    state = token != null ? AuthState.authenticated : AuthState.unauthenticated;
  }

  /// Login - save token
  Future<void> login(String token) async {
    await _secureStorage.saveToken(token);
    state = AuthState.authenticated;
  }

  /// Logout - clear token
  Future<void> logout() async {
    await _secureStorage.deleteToken();
    state = AuthState.unauthenticated;
  }
}

/// Provider for SecureStorage
final secureStorageProvider = Provider<SecureStorage>((ref) {
  return SecureStorage();
});

/// Provider for AuthNotifier
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  return AuthNotifier(secureStorage);
});
