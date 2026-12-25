import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/config.dart';

class AuthState {
  const AuthState({this.token, this.email});

  final String? token;
  final String? email;

  bool get isSignedIn => token != null;
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  Future<void> signIn({required String email, required String password}) async {
    if (email.trim().isEmpty || password.isEmpty) throw const ApiException('Enter your email and password');
    final dio = createDio(baseUrl: AppConfig.apiBaseUrl);
    try {
      final json = await ApiClient(dio).post<Map<String, dynamic>>('/api/v1/admin/login', {
        'email': email.trim(),
        'password': password,
      });
      state = AuthState(token: json['token'] as String, email: json['email'] as String);
    } finally {
      dio.close();
    }
  }

  Future<void> signOut() async {
    final token = state.token;
    state = const AuthState();
    if (token == null) return;
    final dio = createDio(baseUrl: AppConfig.apiBaseUrl, token: token);
    try {
      await ApiClient(dio).post<Object>('/api/v1/admin/logout', const {});
    } catch (_) {
    } finally {
      dio.close();
    }
  }

  void sessionExpired() => state = const AuthState();
}
