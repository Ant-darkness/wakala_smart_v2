import '../../domain/entities/mobile_network.dart';
import '../../domain/entities/network_float.dart';
import '../../domain/repositories/networks_repository.dart';
import '../datasources/networks_remote_datasource.dart';

class NetworksRepositoryImpl implements NetworksRepository {
  NetworksRepositoryImpl({required this._remoteDatasource});

  final NetworksRemoteDatasource _remoteDatasource;

  @override
  Future<List<MobileNetwork>> getNetworks({bool forceRefresh = false}) async {
    final models = await _remoteDatasource.getNetworks(
      forceRefresh: forceRefresh,
    );

    return models.map<MobileNetwork>((model) => model).toList(growable: false);
  }

  @override
  Future<List<NetworkFloat>> getNetworkFloats({
    bool forceRefresh = false,
  }) async {
    final models = await _remoteDatasource.getNetworkFloats(
      forceRefresh: forceRefresh,
    );

    return models.map<NetworkFloat>((model) => model).toList(growable: false);
  }
}
