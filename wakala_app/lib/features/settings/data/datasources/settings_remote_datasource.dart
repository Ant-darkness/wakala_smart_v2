import '../../../../core/network/api_client.dart';
import '../models/app_settings_model.dart';
import '../models/smart_threshold_model.dart';

class SettingsRemoteDatasource {
  SettingsRemoteDatasource({
    required this._apiClient,
    required this.settingsEndpoint,
    required this.thresholdsEndpoint,
  });

  final ApiClient _apiClient;

  final String settingsEndpoint;
  final String thresholdsEndpoint;

  Future<AppSettingsModel> getAppSettings() async {
    final response = await _apiClient.get(settingsEndpoint);
    return AppSettingsModel.fromJson(_asMap(response));
  }

  Future<AppSettingsModel> updateAppSettings(
    Map<String, Object?> values,
  ) async {
    final response = await _apiClient.put(
      settingsEndpoint,
      data: {'values': values},
    );

    return AppSettingsModel.fromJson(_asMap(response));
  }

  Future<List<SmartThresholdModel>> getSmartThresholds() async {
    final response = await _apiClient.get(thresholdsEndpoint);
    final payload = _unwrap(response);

    if (payload is! List) {
      throw const FormatException('Invalid smart thresholds response.');
    }

    return payload
        .whereType<Map>()
        .map(
          (item) =>
              SmartThresholdModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(growable: false);
  }

  Future<SmartThresholdModel> updateSmartThreshold(
    SmartThresholdModel setting,
  ) async {
    final response = await _apiClient.put(
      '$thresholdsEndpoint/${Uri.encodeComponent(setting.id)}',
      data: setting.toJson(),
    );

    return SmartThresholdModel.fromJson(_asMap(response));
  }

  Map<String, dynamic> _asMap(Object? response) {
    final payload = _unwrap(response);

    if (payload is! Map) {
      throw const FormatException('Invalid settings response.');
    }

    return Map<String, dynamic>.from(payload);
  }

  Object? _unwrap(Object? response) {
    if (response is Map && response.containsKey('data')) {
      return response['data'];
    }

    return response;
  }
}
