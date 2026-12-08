import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityController extends ChangeNotifier {
  ConnectivityController({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity() {
    _subscription = _connectivity.onConnectivityChanged.listen(
      _handleConnectivity,
      onError: (_) => _setOnline(false),
    );

    unawaited(refresh());
  }

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _isOnline = false;

  bool get isOnline => _isOnline;

  Future<void> refresh() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _handleConnectivity(results);
    } catch (_) {
      _setOnline(false);
    }
  }

  void _handleConnectivity(List<ConnectivityResult> results) {
    _setOnline(results.any((result) => result != ConnectivityResult.none));
  }

  void _setOnline(bool value) {
    if (_isOnline == value) return;

    _isOnline = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
