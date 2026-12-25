import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/auth_controller.dart';
import 'api_exception.dart';
import 'config.dart';

Dio createDio({required String baseUrl, String? token}) => Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 10),
        headers: {if (token != null) 'Authorization': 'Bearer $token'},
      ),
    );

final apiClientProvider = Provider<ApiClient>((ref) {
  final token = ref.watch(authControllerProvider.select((s) => s.token));
  final client = ApiClient(
    createDio(baseUrl: AppConfig.apiBaseUrl, token: token),
    onUnauthorized: () => ref.read(authControllerProvider.notifier).sessionExpired(),
  );
  ref.onDispose(client.close);
  return client;
});

class ApiClient {
  ApiClient(this._dio, {this.onUnauthorized});

  final Dio _dio;
  final void Function()? onUnauthorized;

  Future<T> get<T>(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get<T>(path, queryParameters: query));

  Future<T> post<T>(String path, Object body) => _send(() => _dio.post<T>(path, data: body));

  Future<T> put<T>(String path, Object body) => _send(() => _dio.put<T>(path, data: body));

  Future<void> delete(String path) => _send(() => _dio.delete<void>(path));

  void close() => _dio.close();

  Future<T> _send<T>(Future<Response<T>> Function() request) async {
    try {
      return (await request()).data as T;
    } catch (e) {
      final error = ApiException.from(e);
      if (error.isUnauthorized) onUnauthorized?.call();
      throw error;
    }
  }
}
