enum DailyRegisterStatus { open, closed }

class DailyRegister {
  const DailyRegister({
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

  /// Decimal value stored as a string to avoid floating-point errors.
  final String openingBalance;

  /// Decimal value stored as a string to avoid floating-point errors.
  final String? closingBalance;

  final String? notes;

  bool get isOpen => status == DailyRegisterStatus.open;

  bool get isClosed => status == DailyRegisterStatus.closed;

  DailyRegister copyWith({
    String? id,
    DateTime? registerDate,
    DailyRegisterStatus? status,
    DateTime? openedAt,
    DateTime? closedAt,
    String? openingBalance,
    String? closingBalance,
    String? notes,
  }) {
    return DailyRegister(
      id: id ?? this.id,
      registerDate: registerDate ?? this.registerDate,
      status: status ?? this.status,
      openedAt: openedAt ?? this.openedAt,
      closedAt: closedAt ?? this.closedAt,
      openingBalance: openingBalance ?? this.openingBalance,
      closingBalance: closingBalance ?? this.closingBalance,
      notes: notes ?? this.notes,
    );
  }
}
