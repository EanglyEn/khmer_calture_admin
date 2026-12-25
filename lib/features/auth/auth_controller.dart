import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/config.dart';

class AuthState {
  const AuthState({this.adminKey});

  final String? adminKey;

  bool get isSignedIn => adminKey != null;
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  Future<void> signIn(String key) async {
    final trimmed = key.trim();
    if (trimmed.isEmpty) throw const ApiException('Enter the admin key');
    final dio = createDio(baseUrl: AppConfig.apiBaseUrl, adminKey: trimmed);
    try {
      await ApiClient(dio).get<Object>('/api/v1/admin/session');
    } on ApiException catch (e) {
      if (e.isUnauthorized) throw const ApiException('Wrong admin key');
      rethrow;
    } finally {
      dio.close();
    }
    state = AuthState(adminKey: trimmed);
  }

  void signOut() => state = const AuthState();
}
