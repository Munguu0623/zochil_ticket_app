import '../../../core/models/user_profile.dart';

class ProfileOverview {
  const ProfileOverview({
    required this.profile,
    required this.role,
    required this.status,
    required this.settings,
  });

  final UserProfile profile;
  final String role;
  final String status;
  final ProfileSettings settings;

  factory ProfileOverview.fromJson(Map<String, dynamic> json) {
    return ProfileOverview(
      profile: UserProfile.fromJson(json),
      role: json['role'] as String? ?? 'Inspector',
      status: json['status'] as String? ?? 'active',
      settings: ProfileSettings.fromJson(
        json['settings'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }

  factory ProfileOverview.fromProfile(UserProfile profile) {
    return ProfileOverview(
      profile: profile,
      role: 'Inspector',
      status: 'active',
      settings: ProfileSettings.defaults,
    );
  }
}

class ProfileSettings {
  const ProfileSettings({
    required this.language,
    required this.theme,
    required this.hapticsEnabled,
    required this.apiEnvironment,
  });

  final String language;
  final String theme;
  final bool hapticsEnabled;
  final String apiEnvironment;

  static const defaults = ProfileSettings(
    language: 'Монгол',
    theme: 'Авто',
    hapticsEnabled: true,
    apiEnvironment: 'Local',
  );

  factory ProfileSettings.fromJson(Map<String, dynamic> json) {
    return ProfileSettings(
      language: json['language'] as String? ?? defaults.language,
      theme: json['theme'] as String? ?? defaults.theme,
      hapticsEnabled:
          json['hapticsEnabled'] as bool? ?? defaults.hapticsEnabled,
      apiEnvironment:
          json['apiEnvironment'] as String? ?? defaults.apiEnvironment,
    );
  }
}
