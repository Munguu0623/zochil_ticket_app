import '../../../core/models/user_profile.dart';

class AuthSession {
  const AuthSession({
    required this.token,
    required this.expiresAt,
    required this.inspector,
  });

  final String token;
  final DateTime expiresAt;
  final UserProfile inspector;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      token: json['token'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      inspector: UserProfile.fromLogin(
        json['inspector'] as Map<String, dynamic>,
      ),
    );
  }
}
