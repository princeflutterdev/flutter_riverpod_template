import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../constants/app_constants.dart';

part 'token_storage.g.dart';

/// Secure wrapper around [FlutterSecureStorage] for auth tokens.
class TokenStorage {
  const TokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  Future<String?> readToken() {
    return _storage.read(key: AppConstants.authTokenKey);
  }

  Future<void> saveToken(String token) {
    return _storage.write(key: AppConstants.authTokenKey, value: token);
  }

  Future<void> clearToken() {
    return _storage.delete(key: AppConstants.authTokenKey);
  }
}

@Riverpod(keepAlive: true)
TokenStorage tokenStorage(Ref ref) {
  return const TokenStorage(FlutterSecureStorage());
}
