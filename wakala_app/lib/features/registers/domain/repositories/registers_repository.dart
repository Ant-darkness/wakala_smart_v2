import '../entities/daily_register.dart';

abstract class RegistersRepository {
  /// Returns registers with pagination.
  Future<List<DailyRegister>> getRegisters({int limit = 100, int offset = 0});

  /// Watches all registers.
  Stream<List<DailyRegister>> watchRegisters();

  /// Finds a register by its ID.
  Future<DailyRegister?> getRegisterById(String id);

  /// Finds a register using YYYY-MM-DD.
  Future<DailyRegister?> getRegisterByDate(String date);

  /// Returns the currently open register, if available.
  Future<DailyRegister?> getOpenRegister();

  /// Returns all registers currently marked OPEN.
  Future<List<DailyRegister>> getOpenRegisters();

  /// Creates a daily register.
  Future<void> createRegister(DailyRegister register);

  /// Updates an existing register.
  Future<void> updateRegister(DailyRegister register);

  /// Closes an open register with reconciliation values.
  Future<void> closeRegister({
    required String id,
    required String closingBalance,
    required String expectedBalance,
    required String actualBalance,
    required String variance,
    required String closedBy,
    required DateTime closedAt,
    String? notes,
  });

  /// Counts registers currently marked OPEN.
  Future<int> countOpenRegisters();

  /// Counts registers currently marked CLOSED.
  Future<int> countClosedRegisters();
}
