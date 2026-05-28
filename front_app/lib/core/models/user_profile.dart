class InspectorStats {
  const InspectorStats({
    required this.todayScans,
    required this.validToday,
    required this.successRate,
  });

  final int todayScans;
  final int validToday;
  final int successRate;

  static const zero = InspectorStats(
    todayScans: 0,
    validToday: 0,
    successRate: 0,
  );

  factory InspectorStats.fromJson(Map<String, dynamic> j) => InspectorStats(
    todayScans: j['todayScans'] as int,
    validToday: j['validToday'] as int,
    successRate: j['successRate'] as int,
  );
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.gate,
    this.stats = InspectorStats.zero,
  });

  final String id;
  final String name;
  final String email;
  final String gate;
  final InspectorStats stats;

  /// Avatar initials computed from the name (handles hyphenated Mongolian names).
  String get initials {
    final parts = name
        .replaceAll('.', ' ')
        .split(RegExp(r'[\s\-]+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    return parts.isEmpty ? '?' : parts;
  }

  String get displayId => 'INS-${id.substring(0, 8).toUpperCase()}';

  /// Constructs a minimal profile from the login response inspector object.
  factory UserProfile.fromLogin(Map<String, dynamic> j) => UserProfile(
    id: j['id'] as String,
    name: j['name'] as String,
    email: j['email'] as String,
    gate: j['gate'] as String,
  );

  /// Constructs a full profile including stats from GET /auth/me.
  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    id: j['id'] as String,
    name: j['name'] as String,
    email: j['email'] as String,
    gate: j['gate'] as String,
    stats: InspectorStats.fromJson(j['stats'] as Map<String, dynamic>),
  );
}
