import '../entities/mobile_network.dart';
import '../entities/network_float.dart';

abstract interface class NetworksRepository {
  /// Retrieves available mobile networks.
  Future<List<MobileNetwork>> getNetworks({bool forceRefresh = false});

  /// Retrieves float records associated with mobile networks.
  Future<List<NetworkFloat>> getNetworkFloats({bool forceRefresh = false});
}
