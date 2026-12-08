import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/sync_operation.dart';
import '../models/sync_batch_result_model.dart';

class SyncRemoteDatasource {
  SyncRemoteDatasource({required this._apiClient});

  final ApiClient _apiClient;

  Future<SyncPushResultModel> pushOperations({
    required List<SyncOperation> operations,
    required String deviceId,
  }) async {
    if (operations.isEmpty) {
      return const SyncPushResultModel(results: []);
    }

    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.syncPush,
      data: {
        'device_id': deviceId,
        'operations': operations.map((item) {
          return {
            'id': item.id,
            'entity_type': item.entityType,
            'entity_id': item.entityId,
            'operation': item.operation,
            'payload': item.payload,
            'created_at': item.createdAt,
          };
        }).toList(),
      },
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException('Sync push response haijarudisha data.');
    }

    return SyncPushResultModel.fromJson(data);
  }

  Future<SyncPullResultModel> pullChanges({
    required String deviceId,
    String? cursor,
    int limit = 100,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.syncPull,
      queryParameters: {
        'device_id': deviceId,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit,
      },
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException('Sync pull response haijarudisha data.');
    }

    return SyncPullResultModel.fromJson(data);
  }
}
