import '../network/api_client.dart';

export '../network/api_exception.dart';

class ApiService {
  ApiService(this._client);

  final ApiClient _client;

  void setToken(String token) => _client.setToken(token);
  void clearToken() => _client.clearToken();
}
