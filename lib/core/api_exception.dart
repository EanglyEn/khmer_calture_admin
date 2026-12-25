import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.details = const [], this.statusCode});

  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final response = error.response;
      final data = response?.data;
      if (data is Map && data['error'] is String) {
        return ApiException(
          data['error'] as String,
          details: [for (final d in (data['details'] as List? ?? const [])) '$d'],
          statusCode: response?.statusCode,
        );
      }
      if (response == null) {
        return const ApiException('Cannot reach the API. Is the backend running?');
      }
      return ApiException('Request failed (${response.statusCode})', statusCode: response.statusCode);
    }
    return ApiException('$error');
  }

  final String message;
  final List<String> details;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => details.isEmpty ? message : '$message\n${details.join('\n')}';
}
