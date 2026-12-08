import '../../../../core/database/daos/daily_registers_dao.dart';
import '../models/daily_register_model.dart';

class RegistersLocalDatasource {
  const RegistersLocalDatasource({required this.dailyRegistersDao});

  final DailyRegistersDao dailyRegistersDao;

  Future<List<DailyRegisterModel>> getRegisters({
    int limit = 100,
    int offset = 0,
  }) async {
    final rows = await dailyRegistersDao.getAll(limit: limit, offset: offset);

    return rows.map(DailyRegisterModel.fromDatabase).toList();
  }

  Stream<List<DailyRegisterModel>> watchRegisters() {
    return dailyRegistersDao.watchAll().map(
      (rows) => rows.map(DailyRegisterModel.fromDatabase).toList(),
    );
  }

  Future<DailyRegisterModel?> getRegisterById(String id) async {
    final row = await dailyRegistersDao.getById(id);

    if (row == null) return null;

    return DailyRegisterModel.fromDatabase(row);
  }

  Future<DailyRegisterModel?> getRegisterByDate(String date) async {
    final row = await dailyRegistersDao.getByDate(date);

    if (row == null) return null;

    return DailyRegisterModel.fromDatabase(row);
  }

  Future<DailyRegisterModel?> getOpenRegister() async {
    final row = await dailyRegistersDao.getOpenRegister();

    if (row == null) return null;

    return DailyRegisterModel.fromDatabase(row);
  }

  Future<List<DailyRegisterModel>> getOpenRegisters() async {
    final rows = await dailyRegistersDao.getOpenRegisters();

    return rows.map(DailyRegisterModel.fromDatabase).toList();
  }

  Future<void> createRegister(DailyRegisterModel register) async {
    await dailyRegistersDao.create(register.toCompanion());
  }

  Future<void> updateRegister(DailyRegisterModel register) async {
    await dailyRegistersDao.updateRegister(register.toUpdateCompanion());
  }

  Future<void> closeRegister({
    required String id,
    required String closingBalance,
    required String expectedBalance,
    required String actualBalance,
    required String variance,
    required String closedBy,
    required int closedAt,
    String? notes,
  }) async {
    await dailyRegistersDao.closeRegister(
      id: id,
      closingBalance: closingBalance,
      expectedBalance: expectedBalance,
      actualBalance: actualBalance,
      variance: variance,
      closedBy: closedBy,
      closedAt: closedAt,
      notes: notes,
    );
  }

  Future<int> countOpenRegisters() {
    return dailyRegistersDao.countOpenRegisters();
  }

  Future<int> countClosedRegisters() {
    return dailyRegistersDao.countClosedRegisters();
  }
}
