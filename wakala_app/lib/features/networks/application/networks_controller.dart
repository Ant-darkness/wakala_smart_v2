import 'package:flutter/foundation.dart';

import '../domain/entities/mobile_network.dart';
import '../domain/entities/network_float.dart';
import '../domain/repositories/networks_repository.dart';

class NetworksController extends ChangeNotifier {
  NetworksController({required this._repository});

  final NetworksRepository _repository;

  List<MobileNetwork> _networks = const [];
  List<NetworkFloat> _networkFloats = const [];

  bool _isLoading = false;
  String? _errorMessage;

  List<MobileNetwork> get networks => List.unmodifiable(_networks);

  List<NetworkFloat> get networkFloats => List.unmodifiable(_networkFloats);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  List<MobileNetwork> get activeNetworks =>
      _networks.where((network) => network.isActive).toList(growable: false);

  Future<void> loadNetworks({bool forceRefresh = false}) async {
    _setLoading(true);

    try {
      final result = await _repository.getNetworks(forceRefresh: forceRefresh);

      _networks = List.unmodifiable(result);
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Imeshindikana kupata taarifa za mitandao.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadNetworkFloats({bool forceRefresh = false}) async {
    _setLoading(true);

    try {
      final result = await _repository.getNetworkFloats(
        forceRefresh: forceRefresh,
      );

      _networkFloats = List.unmodifiable(result);
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Imeshindikana kupata taarifa za float.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadAll({bool forceRefresh = false}) async {
    _setLoading(true);

    try {
      final results = await Future.wait([
        _repository.getNetworks(forceRefresh: forceRefresh),
        _repository.getNetworkFloats(forceRefresh: forceRefresh),
      ]);

      _networks = List.unmodifiable(results[0] as List<MobileNetwork>);
      _networkFloats = List.unmodifiable(results[1] as List<NetworkFloat>);
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Imeshindikana kupata taarifa za mitandao.';
    } finally {
      _setLoading(false);
    }
  }

  List<NetworkFloat> getFloatsForNetwork(String networkId) {
    return _networkFloats
        .where((networkFloat) => networkFloat.networkId == networkId)
        .toList(growable: false);
  }

  void clearError() {
    if (_errorMessage == null) return;

    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
