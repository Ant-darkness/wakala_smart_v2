import 'dart:async';

import 'package:flutter/widgets.dart';

class AppLifecycleService with WidgetsBindingObserver {
  AppLifecycleService();

  final StreamController<AppLifecycleState> _stateController =
      StreamController<AppLifecycleState>.broadcast();

  bool _isStarted = false;
  bool _isDisposed = false;

  AppLifecycleState? _currentState;

  Stream<AppLifecycleState> get stateChanges => _stateController.stream;

  AppLifecycleState? get currentState => _currentState;

  bool get isForeground => _currentState == AppLifecycleState.resumed;

  bool get isBackground =>
      _currentState == AppLifecycleState.paused ||
      _currentState == AppLifecycleState.hidden;

  void start() {
    if (_isDisposed) {
      throw StateError('AppLifecycleService has already been disposed.');
    }

    if (_isStarted) return;

    WidgetsBinding.instance.addObserver(this);
    _currentState = WidgetsBinding.instance.lifecycleState;
    _isStarted = true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _currentState = state;

    if (!_isDisposed && !_stateController.isClosed) {
      _stateController.add(state);
    }
  }

  Future<void> dispose() async {
    if (_isDisposed) return;

    if (_isStarted) {
      WidgetsBinding.instance.removeObserver(this);
    }

    _isStarted = false;
    _isDisposed = true;

    await _stateController.close();
  }
}
