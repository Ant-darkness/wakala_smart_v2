class DailyRegister {
  const DailyRegister({
    required this.id,
    required this.registerDate,
    required this.openingBalance,
    this.closingBalance,
    this.expectedBalance,
    this.actualBalance,
    this.variance,
    required this.status,
    this.openedBy,
    this.closedBy,
    required this.openedAt,
    this.closedAt,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
    required this.syncVersion,
  });

  final String id;

  /// Calendar date in YYYY-MM-DD format.
  final String registerDate;

  /// Monetary values are decimal strings.
  final String openingBalance;
  final String? closingBalance;
  final String? expectedBalance;
  final String? actualBalance;
  final String? variance;

  /// OPEN or CLOSED as currently defined by the database.
  final String status;

  final String? openedBy;
  final String? closedBy;

  final DateTime openedAt;
  final DateTime? closedAt;

  final String? notes;

  final DateTime createdAt;
  final DateTime updatedAt;

  final String syncStatus;
  final int syncVersion;

  bool get isOpen => status == 'OPEN';

  bool get isClosed => status == 'CLOSED';

  bool get isSynced => syncStatus == 'SYNCED';

  bool get isPendingSync => syncStatus == 'PENDING';

  DailyRegister copyWith({
    String? id,
    String? registerDate,
    String? openingBalance,
    String? closingBalance,
    String? expectedBalance,
    String? actualBalance,
    String? variance,
    String? status,
    String? openedBy,
    String? closedBy,
    DateTime? openedAt,
    DateTime? closedAt,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
    int? syncVersion,
    bool clearClosingBalance = false,
    bool clearExpectedBalance = false,
    bool clearActualBalance = false,
    bool clearVariance = false,
    bool clearOpenedBy = false,
    bool clearClosedBy = false,
    bool clearClosedAt = false,
    bool clearNotes = false,
  }) {
    return DailyRegister(
      id: id ?? this.id,
      registerDate: registerDate ?? this.registerDate,
      openingBalance: openingBalance ?? this.openingBalance,
      closingBalance: clearClosingBalance
          ? null
          : closingBalance ?? this.closingBalance,
      expectedBalance: clearExpectedBalance
          ? null
          : expectedBalance ?? this.expectedBalance,
      actualBalance: clearActualBalance
          ? null
          : actualBalance ?? this.actualBalance,
      variance: clearVariance ? null : variance ?? this.variance,
      status: status ?? this.status,
      openedBy: clearOpenedBy ? null : openedBy ?? this.openedBy,
      closedBy: clearClosedBy ? null : closedBy ?? this.closedBy,
      openedAt: openedAt ?? this.openedAt,
      closedAt: clearClosedAt ? null : closedAt ?? this.closedAt,
      notes: clearNotes ? null : notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      syncVersion: syncVersion ?? this.syncVersion,
    );
  }
}
