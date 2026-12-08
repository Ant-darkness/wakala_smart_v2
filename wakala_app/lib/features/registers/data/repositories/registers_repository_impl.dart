import '../../domain/entities/daily_register.dart';
import '../../domain/repositories/registers_repository.dart';
import '../datasources/registers_local_datasource.dart';
import '../models/daily_register_model.dart';

class RegistersRepositoryImpl implements RegistersRepository {
  const RegistersRepositoryImpl({required this.localDatasource});

  final RegistersLocalDatasource localDatasource;

  @override
  Future<List<DailyRegister>> getRegisters({
    int limit = 100,
    int offset = 0,
  }) async {
    return localDatasource.getRegisters(limit: limit, offset: offset);
  }

  @override
  Stream<List<DailyRegister>> watchRegisters() {
    return localDatasource.watchRegisters();
  }

  @override
  Future<DailyRegister?> getRegisterById(String id) async {
    return localDatasource.getRegisterById(id);
  }

  @override
  Future<DailyRegister?> getRegisterByDate(String date) async {
    return localDatasource.getRegisterByDate(date);
  }

  @override
  Future<DailyRegister?> getOpenRegister() async {
    return localDatasource.getOpenRegister();
  }

  @override
  Future<List<DailyRegister>> getOpenRegisters() async {
    return localDatasource.getOpenRegisters();
  }

  @override
  Future<void> createRegister(DailyRegister register) async {
    final model = DailyRegisterModel.fromEntity(register);

    await localDatasource.createRegister(model);
  }

  @override
  Future<void> updateRegister(DailyRegister register) async {
    final model = DailyRegisterModel.fromEntity(register);

    await localDatasource.updateRegister(model);
  }

  @override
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
    await localDatasource.closeRegister(
      id: id,
      closingBalance: closingBalance,
      expectedBalance: expectedBalance,
      actualBalance: actualBalance,
      variance: variance,
      closedBy: closedBy,
      closedAt: closedAt.millisecondsSinceEpoch ~/ 1000,
      notes: notes,
    );
  }

  @override
  Future<int> countOpenRegisters() {
    return localDatasource.countOpenRegisters();
  }

  @override
  Future<int> countClosedRegisters() {
    return localDatasource.countClosedRegisters();
  }
}
