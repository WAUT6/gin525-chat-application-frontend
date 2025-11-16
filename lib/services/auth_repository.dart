import '../models/auth_session.dart';
import 'api_client.dart';

class AuthRepository {
  AuthRepository({required this.apiClient});

  final ApiClient apiClient;

  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final response = await apiClient.post('/auth/login/', {
      'username': username,
      'password': password,
    });
    return AuthSession.fromJson(response);
  }

  Future<AuthSession> register({
    required String username,
    required String password,
  }) async {
    final response = await apiClient.post('/auth/register/', {
      'username': username,
      'password': password,
    });
    return AuthSession.fromJson(response);
  }

  Future<void> logout(String token) async {
    await apiClient.post('/auth/logout/', {}, token: token);
  }
}
