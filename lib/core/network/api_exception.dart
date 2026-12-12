import 'package:dio/dio.dart';

/// Unified exception mapped from [DioException] with user-friendly messages.
class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
        return const ApiException(
          message: 'Connection timed out. Please check your internet connection.',
        );
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          message: 'The server took too long to respond. Please try again.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'Unable to reach the server. Please check your network.',
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'A secure connection could not be established.',
        );
      case DioExceptionType.cancel:
        return const ApiException(message: 'The request was cancelled.');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final serverMessage = _extractMessage(error.response?.data);
        return ApiException(
          message: serverMessage ?? _defaultMessageForStatus(statusCode),
          statusCode: statusCode,
        );
      case DioExceptionType.unknown:
        return ApiException(
          message: error.message?.isNotEmpty == true
              ? error.message!
              : 'An unexpected network error occurred.',
        );
    }
  }

  static String? _extractMessage(Object? data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
    }
    return null;
  }

  static String _defaultMessageForStatus(int? statusCode) {
    return switch (statusCode) {
      400 => 'Invalid request. Please check your input.',
      401 => 'Your session has expired. Please sign in again.',
      403 => 'You do not have permission to perform this action.',
      404 => 'The requested resource was not found.',
      422 => 'Validation failed. Please review your entries.',
      500 || 502 || 503 => 'Server error. Please try again later.',
      _ => 'Something went wrong (status ${statusCode ?? 'unknown'}).',
    };
  }

  @override
  String toString() => message;
}
