import '../../domain/entities/network_float.dart';

class NetworkFloatModel extends NetworkFloat {
  const NetworkFloatModel({
    required super.id,
    required super.networkId,
    required super.amount,
    super.currency,
    super.updatedAt,
  });

  factory NetworkFloatModel.fromJson(Map<String, dynamic> json) {
    final id = _readString(json, const ['id', 'float_id']);
    final networkId = _readString(json, const ['network_id', 'networkId']);
    final amount = _readString(json, const [
      'amount',
      'balance',
      'float_amount',
    ]);

    if (id.isEmpty) {
      throw const FormatException('Network float response has no ID.');
    }

    if (networkId.isEmpty) {
      throw const FormatException('Network float response has no network ID.');
    }

    if (amount.isEmpty) {
      throw const FormatException('Network float response has no amount.');
    }

    return NetworkFloatModel(
      id: id,
      networkId: networkId,
      amount: amount,
      currency: _readString(json, const ['currency'], defaultValue: 'TZS'),
      updatedAt: _readDateTime(json, const ['updated_at', 'updatedAt']),
    );
  }

  factory NetworkFloatModel.fromEntity(NetworkFloat networkFloat) {
    return NetworkFloatModel(
      id: networkFloat.id,
      networkId: networkFloat.networkId,
      amount: networkFloat.amount,
      currency: networkFloat.currency,
      updatedAt: networkFloat.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'network_id': networkId,
      'amount': amount,
      'currency': currency,
      if (updatedAt != null) 'updated_at': updatedAt!.toUtc().toIso8601String(),
    };
  }

  static String _readString(
    Map<String, dynamic> json,
    List<String> keys, {
    String defaultValue = '',
  }) {
    for (final key in keys) {
      final value = json[key];

      if (value is String) return value.trim();
      if (value is num) return value.toString();
    }

    return defaultValue;
  }

  static DateTime? _readDateTime(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value is DateTime) return value;

      if (value is String && value.trim().isNotEmpty) {
        final parsed = DateTime.tryParse(value);

        if (parsed != null) return parsed.toLocal();
      }

      if (value is int) {
        final milliseconds = value.abs() < 100000000000 ? value * 1000 : value;

        return DateTime.fromMillisecondsSinceEpoch(
          milliseconds,
          isUtc: true,
        ).toLocal();
      }
    }

    return null;
  }
}
