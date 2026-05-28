import '../../../core/network/api_client.dart';
import '../models/profile_overview.dart';

class ProfileRepository {
  const ProfileRepository(this._client);

  final ApiClient _client;

  Future<ProfileOverview> getProfile() async {
    final json = await _client.get('/profile');
    return ProfileOverview.fromJson(json);
  }
}
