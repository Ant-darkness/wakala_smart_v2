import '../domain/entities/daily_register.dart';
import '../domain/repositories/registers_repository.dart';

class RegistersController {
  RegistersController({required this.registersRepository});

  final RegistersRepository registersRepository;

  bool isLoading = false;
  bool isSaving = false;

  Object? error;

  List<DailyRegister> registers = [];

  int openRegisterCount = 0;
  int closedRegisterCount = 0;

  DailyRegister? currentOpenRegister;

  /// Loads registers and register statistics.
  Future<void> loadRegisters({int limit = 100, int offset = 0}) async {
    isLoading = true;
    error = null;

    try {
      final results = await Future.wait([
        registersRepository.getRegisters(limit: limit, offset: offset),
        registersRepository.countOpenRegisters(),
        registersRepository.countClosedRegisters(),
        registersRepository.getOpenRegister(),
      ]);

      registers = results[0] as List<DailyRegister>;
      openRegisterCount = results[1] as int;
      closedRegisterCount = results[2] as int;
      currentOpenRegister = results[3] as DailyRegister?;
    } catch (e) {
      error = e;
      rethrow;
    } finally {
      isLoading = false;
    }
  }

  /// Refreshes register data.
  Future<void> refresh() {
    return loadRegisters();
  }

  /// Watches register changes from the local database.
  Stream<List<DailyRegister>> watchRegisters() {
    return registersRepository.watchRegisters();
  }

  /// Finds a register by ID.
  Future<DailyRegister?> getRegisterById(String id) {
    return registersRepository.getRegisterById(id);
  }

  /// Finds a register by calendar date.
  Future<DailyRegister?> getRegisterByDate(String date) {
    return registersRepository.getRegisterByDate(date);
  }

  /// Retrieves the currently open register.
  Future<DailyRegister?> getOpenRegister() async {
    final register = await registersRepository.getOpenRegister();

    currentOpenRegister = register;

    return register;
  }

  /// Retrieves all registers marked OPEN.
  Future<List<DailyRegister>> getOpenRegisters() {
    return registersRepository.getOpenRegisters();
  }

  /// Creates a new daily register.
  Future<void> createRegister(DailyRegister register) async {
    isSaving = true;
    error = null;

    try {
      await registersRepository.createRegister(register);
      await loadRegisters();
    } catch (e) {
      error = e;
      rethrow;
    } finally {
      isSaving = false;
    }
  }

  /// Updates an existing register.
  Future<void> updateRegister(DailyRegister register) async {
    isSaving = true;
    error = null;

    try {
      await registersRepository.updateRegister(register);
      await loadRegisters();
    } catch (e) {
      error = e;
      rethrow;
    } finally {
      isSaving = false;
    }
  }

  /// Closes an open register using supplied reconciliation values.
  ///
  /// Expected balance and variance must be calculated and validated
  /// by the business logic before calling this method.
  Future<void> closeRegister({
    required String id,
    required String closingBalance,
    required String expectedBalance,
    required String actualBalance,
    required String variance,
    required String closedBy,
    required DateTime closedAt,
    String? notes,
  }) async {
    isSaving = true;
    error = null;

    try {
      await registersRepository.closeRegister(
        id: id,
        closingBalance: closingBalance,
        expectedBalance: expectedBalance,
        actualBalance: actualBalance,
        variance: variance,
        closedBy: closedBy,
        closedAt: closedAt,
        notes: notes,
      );

      await loadRegisters();
    } catch (e) {
      error = e;
      rethrow;
    } finally {
      isSaving = false;
    }
  }

  /// Refreshes the number of open registers.
  Future<void> loadOpenRegisterCount() async {
    openRegisterCount = await registersRepository.countOpenRegisters();
  }

  /// Refreshes the number of closed registers.
  Future<void> loadClosedRegisterCount() async {
    closedRegisterCount = await registersRepository.countClosedRegisters();
  }
}
