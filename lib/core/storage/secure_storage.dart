import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wrapper around FlutterSecureStorage for managing JWT tokens
class SecureStorage {
  static const _tokenKey = 'auth_token';
  
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  /// Save JWT token to secure storage
  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  /// Retrieve JWT token from secure storage
  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// Delete JWT token from secure storage
  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  /// Clear all data from secure storage
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
