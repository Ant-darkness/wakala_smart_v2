import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/entities/sync_status.dart';
import '../domain/repositories/sync_repository.dart';
import 'connectivity_controller.dart';

class SyncControllerState {
  const SyncControllerState({
    this.isSyncing = false,
    this.isOnline = false,
    this.pendingCount = 0,
    this.status = SyncStatus.idle,
    this.lastSuccessfulSync,
    this.lastError,
  });

  final bool isSyncing;
  final bool isOnline;
  final int pendingCount;
  final SyncStatus status;
  final DateTime? lastSuccessfulSync;
  final String? lastError;

  SyncControllerState copyWith({
    bool? isSyncing,
    bool? isOnline,
    int? pendingCount,
    SyncStatus? status,
    DateTime? lastSuccessfulSync,
    String? lastError,
    bool clearLastError = false,
    bool clearLastSuccessfulSync = false,
  }) {
    return SyncControllerState(
      isSyncing: isSyncing ?? this.isSyncing,
      isOnline: isOnline ?? this.isOnline,
      pendingCount: pendingCount ?? this.pendingCount,
      status: status ?? this.status,
      lastSuccessfulSync: clearLastSuccessfulSync
          ? null
          : lastSuccessfulSync ?? this.lastSuccessfulSync,
      lastError: clearLastError ? null : lastError ?? this.lastError,
    );
  }
}

class SyncController extends ChangeNotifier {
  SyncController({
    required this._repository,
    required this._connectivityController,
  }) {
    _connectivityController.addListener(_onConnectivityChanged);

    _pendingSubscription = _repository.watchPendingCount().listen(
      _onPendingCountChanged,
    );

    _statusSubscription = _repository.watchSyncStatus().listen(
      _onStatusChanged,
    );

    unawaited(refresh());
  }

  final SyncRepository _repository;
  final ConnectivityController _connectivityController;

  StreamSubscription<int>? _pendingSubscription;
  StreamSubscription<SyncStatus>? _statusSubscription;

  SyncControllerState _state = const SyncControllerState();

  SyncControllerState get state => _state;

  void _onConnectivityChanged() {
    _update(_state.copyWith(isOnline: _connectivityController.isOnline));
  }

  void _onPendingCountChanged(int count) {
    _update(_state.copyWith(pendingCount: count));
  }

  void _onStatusChanged(SyncStatus status) {
    _update(_state.copyWith(status: status));
  }

  Future<void> refresh() async {
    await _connectivityController.refresh();

    try {
      final values = await Future.wait<Object?>([
        _repository.getPendingCount(),
        _repository.getSyncStatus(),
        _repository.getLastSuccessfulSync(),
        _repository.getLastSyncError(),
      ]);

      _update(
        _state.copyWith(
          isOnline: _connectivityController.isOnline,
          pendingCount: values[0] as int,
          status: values[1] as SyncStatus,
          lastSuccessfulSync: values[2] as DateTime?,
          lastError: values[3] as String?,
          clearLastError: values[3] == null,
          clearLastSuccessfulSync: values[2] == null,
        ),
      );
    } catch (error) {
      _update(_state.copyWith(lastError: error.toString()));
    }
  }

  Future<void> synchronize() async {
    if (_state.isSyncing) return;

    await _connectivityController.refresh();

    if (!_connectivityController.isOnline) {
      _update(
        _state.copyWith(
          isOnline: false,
          lastError: 'Hakuna internet. Taarifa zitasubiri muunganisho.',
        ),
      );
      return;
    }

    _update(
      _state.copyWith(
        isSyncing: true,
        isOnline: true,
        status: SyncStatus.running,
        clearLastError: true,
      ),
    );

    try {
      await _repository.synchronize();

      final lastSync = await _repository.getLastSuccessfulSync();
      final pending = await _repository.getPendingCount();

      _update(
        _state.copyWith(
          isSyncing: false,
          status: SyncStatus.success,
          pendingCount: pending,
          lastSuccessfulSync: lastSync,
          clearLastError: true,
        ),
      );
    } catch (error) {
      final pending = await _repository.getPendingCount();

      _update(
        _state.copyWith(
          isSyncing: false,
          status: SyncStatus.failed,
          pendingCount: pending,
          lastError: error.toString(),
        ),
      );
    }
  }

  void _update(SyncControllerState newState) {
    _state = newState;
    notifyListeners();
  }

  @override
  void dispose() {
    _connectivityController.removeListener(_onConnectivityChanged);
    _pendingSubscription?.cancel();
    _statusSubscription?.cancel();
    super.dispose();
  }
}
