import '../../../core/models/user_profile.dart';
import '../../../core/network/api_client.dart';
import '../models/auth_session.dart';
import '../models/login_credentials.dart';

class AuthRepository {
  const AuthRepository(this._client);

  final ApiClient _client;

  Future<AuthSession> login(LoginCredentials credentials) async {
    final json = await _client.post(
      '/auth/login',
      body: credentials.toJson(),
      authenticated: false,
    );
    return AuthSession.fromJson(json);
  }

  Future<UserProfile> getMe() async {
    final json = await _client.get('/auth/me');
    return UserProfile.fromJson(json);
  }

  Future<void> logout() async {
    await _client.post('/auth/logout');
  }
}
