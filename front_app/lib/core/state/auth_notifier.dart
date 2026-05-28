import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

class AuthNotifier extends ChangeNotifier {
  String? _token;
  DateTime? _expiresAt;
  UserProfile? _profile;

  String? get token => _token;
  DateTime? get expiresAt => _expiresAt;
  UserProfile? get profile => _profile;
  bool get isLoggedIn => _token != null && !isSessionExpired;
  bool get isSessionExpired {
    final expiresAt = _expiresAt;
    return expiresAt != null && DateTime.now().isAfter(expiresAt);
  }

  void setSession({
    required String token,
    required UserProfile profile,
    required DateTime expiresAt,
  }) {
    _token = token;
    _profile = profile;
    _expiresAt = expiresAt;
    notifyListeners();
  }

  void restoreSession({
    required String token,
    required DateTime expiresAt,
    UserProfile? profile,
  }) {
    _token = token;
    _profile = profile;
    _expiresAt = expiresAt;
    notifyListeners();
  }

  void updateProfile(UserProfile profile) {
    _profile = profile;
    notifyListeners();
  }

  void clear() {
    _token = null;
    _expiresAt = null;
    _profile = null;
    notifyListeners();
  }
}
