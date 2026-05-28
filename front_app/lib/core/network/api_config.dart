import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  const ApiConfig._();

  static String get baseUrl {
    const env = String.fromEnvironment('API_BASE_URL');
    if (env.isNotEmpty) return env;
    if (kIsWeb) {
      // Detect from current browser URL — works for localhost and LAN IP
      final base = Uri.base;
      return '${base.scheme}://${base.host}:3000';
    }
    // Android emulator default — override with --dart-define=API_BASE_URL=http://x.x.x.x:3000
    return 'http://10.0.2.2:3000';
  }

  static const timeout = Duration(seconds: 10);
}
