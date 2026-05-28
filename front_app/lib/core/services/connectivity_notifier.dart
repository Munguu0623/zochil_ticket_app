import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityNotifier extends ChangeNotifier {
  ConnectivityNotifier({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isOffline = false;

  bool get isOffline => _isOffline;

  Future<void> init() async {
    _setStatus(await _connectivity.checkConnectivity());
    _subscription = _connectivity.onConnectivityChanged.listen(_setStatus);
  }

  Future<void> disposeNotifier() async {
    await _subscription?.cancel();
  }

  void _setStatus(List<ConnectivityResult> results) {
    final offline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    if (_isOffline == offline) return;

    _isOffline = offline;
    notifyListeners();
  }
}
