import '../../domain/entities/mobile_network.dart';

class MobileNetworkModel extends MobileNetwork {
  const MobileNetworkModel({
    required super.id,
    required super.name,
    required super.code,
    super.isActive,
  });

  factory MobileNetworkModel.fromJson(Map<String, dynamic> json) {
    final id = _readString(json, const ['id', 'network_id']);
    final name = _readString(json, const ['name', 'network_name']);
    final code = _readString(json, const ['code', 'network_code']);

    if (id.isEmpty) {
      throw const FormatException('Mobile network response has no ID.');
    }

    if (name.isEmpty) {
      throw const FormatException('Mobile network response has no name.');
    }

    if (code.isEmpty) {
      throw const FormatException('Mobile network response has no code.');
    }

    return MobileNetworkModel(
      id: id,
      name: name,
      code: code,
      isActive: _readBool(json, const [
        'is_active',
        'isActive',
        'active',
      ], defaultValue: true),
    );
  }

  factory MobileNetworkModel.fromEntity(MobileNetwork network) {
    return MobileNetworkModel(
      id: network.id,
      name: network.name,
      code: network.code,
      isActive: network.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'code': code, 'is_active': isActive};
  }

  static String _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value is String) return value.trim();
      if (value is num) return value.toString();
    }

    return '';
  }

  static bool _readBool(
    Map<String, dynamic> json,
    List<String> keys, {
    required bool defaultValue,
  }) {
    for (final key in keys) {
      final value = json[key];

      if (value is bool) return value;
      if (value is num) return value != 0;

      if (value is String) {
        switch (value.trim().toLowerCase()) {
          case 'true':
          case '1':
          case 'yes':
            return true;
          case 'false':
          case '0':
          case 'no':
            return false;
        }
      }
    }

    return defaultValue;
  }
}
