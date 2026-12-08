import '../models/mobile_network_model.dart';
import '../models/network_float_model.dart';

class NetworksRemoteDatasource {
  NetworksRemoteDatasource({
    required this._fetchNetworks,
    required this._fetchNetworkFloats,
  });

  final Future<List<Map<String, dynamic>>> Function({
    required bool forceRefresh,
  })
  _fetchNetworks;

  final Future<List<Map<String, dynamic>>> Function({
    required bool forceRefresh,
  })
  _fetchNetworkFloats;

  Future<List<MobileNetworkModel>> getNetworks({
    bool forceRefresh = false,
  }) async {
    final response = await _fetchNetworks(forceRefresh: forceRefresh);

    return response.map(MobileNetworkModel.fromJson).toList(growable: false);
  }

  Future<List<NetworkFloatModel>> getNetworkFloats({
    bool forceRefresh = false,
  }) async {
    final response = await _fetchNetworkFloats(forceRefresh: forceRefresh);

    return response.map(NetworkFloatModel.fromJson).toList(growable: false);
  }
}
