import '../../domain/entities/daily_register.dart';

class DailyRegisterModel {
  const DailyRegisterModel({
    required this.id,
    required this.registerDate,
    required this.status,
    this.openedAt,
    this.closedAt,
    this.openingBalance = '0',
    this.closingBalance,
    this.notes,
  });

  final String id;
  final DateTime registerDate;
  final DailyRegisterStatus status;
  final DateTime? openedAt;
  final DateTime? closedAt;
  final String openingBalance;
  final String? closingBalance;
  final String? notes;

  factory DailyRegisterModel.fromJson(Map<String, dynamic> json) {
    return DailyRegisterModel(
      id: (json['id'] ?? '').toString(),
      registerDate:
          _parseDate(json['register_date'] ?? json['registerDate']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      status: _parseStatus(json['status']),
      openedAt: _parseDate(json['opened_at'] ?? json['openedAt']),
      closedAt: _parseDate(json['closed_at'] ?? json['closedAt']),
      openingBalance: _decimalString(
        json['opening_balance'] ?? json['openingBalance'],
        fallback: '0',
      ),
      closingBalance: _nullableDecimalString(
        json['closing_balance'] ?? json['closingBalance'],
      ),
      notes: json['notes']?.toString(),
    );
  }

  factory DailyRegisterModel.fromEntity(DailyRegister entity) {
    return DailyRegisterModel(
      id: entity.id,
      registerDate: entity.registerDate,
      status: entity.status,
      openedAt: entity.openedAt,
      closedAt: entity.closedAt,
      openingBalance: entity.openingBalance,
      closingBalance: entity.closingBalance,
      notes: entity.notes,
    );
  }

  DailyRegister toEntity() {
    return DailyRegister(
      id: id,
      registerDate: registerDate,
      status: status,
      openedAt: openedAt,
      closedAt: closedAt,
      openingBalance: openingBalance,
      closingBalance: closingBalance,
      notes: notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'register_date': registerDate.toIso8601String(),
      'status': status.name.toUpperCase(),
      if (openedAt != null) 'opened_at': openedAt!.toIso8601String(),
      if (closedAt != null) 'closed_at': closedAt!.toIso8601String(),
      'opening_balance': openingBalance,
      if (closingBalance != null) 'closing_balance': closingBalance,
      if (notes != null) 'notes': notes,
    };
  }

  static DailyRegisterStatus _parseStatus(Object? value) {
    final normalized = value?.toString().toLowerCase();

    return switch (normalized) {
      'closed' || 'completed' => DailyRegisterStatus.closed,
      _ => DailyRegisterStatus.open,
    };
  }

  static DateTime? _parseDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
    }
    return null;
  }

  static String _decimalString(Object? value, {required String fallback}) {
    if (value == null) return fallback;
    if (value is num) return value.toString();
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return fallback;
  }

  static String? _nullableDecimalString(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toString();
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return null;
  }
}
