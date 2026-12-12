import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/auth_user.dart';

part 'auth_repository.g.dart';

/// Handles session restoration, sign-in, and sign-out operations.
class AuthRepository {
  AuthRepository(this._dio, this._tokenStorage);

  // ignore: unused_field
  final Dio _dio;
  final TokenStorage _tokenStorage;

  Future<AuthUser?> restoreSession() async {
    try {
      final token = await _tokenStorage.readToken();
      if (token == null || token.isEmpty) {
        return null;
      }

      // TODO: Replace with live /me endpoint.
      // Example:
      // final response = await _dio.get<Map<String, dynamic>>('/me');
      // return AuthUser.fromJson(response.data!);
      return const AuthUser(
        id: 'user-1',
        email: 'demo@example.com',
        name: 'Demo User',
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      // TODO: Replace with live /auth/login endpoint.
      // Example:
      // final response = await _dio.post<Map<String, dynamic>>(
      //   '/auth/login',
      //   data: {'email': email, 'password': password},
      // );
      // final token = response.data!['token'] as String;
      // await _tokenStorage.saveToken(token);
      // return AuthUser.fromJson(response.data!['user'] as Map<String, dynamic>);

      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (password.length < 6) {
        throw const ApiException(
          message: 'Password must be at least 6 characters.',
          statusCode: 400,
        );
      }

      await _tokenStorage.saveToken('mock_jwt_token');
      final name = email.split('@').first;
      return AuthUser(
        id: 'user-1',
        email: email,
        name: name.isEmpty ? 'Demo User' : name,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clearToken();
  }
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return AuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(tokenStorageProvider),
  );
}
