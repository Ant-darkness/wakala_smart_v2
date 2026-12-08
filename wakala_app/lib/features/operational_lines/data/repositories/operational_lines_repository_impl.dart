import '../../../../core/database/daos/operational_lines_dao.dart';
import '../../domain/entities/operational_line.dart';
import '../../domain/repositories/operational_lines_repository.dart';
import '../models/operational_line_model.dart';

class OperationalLinesRepositoryImpl implements OperationalLinesRepository {
  OperationalLinesRepositoryImpl({required this._dao});

  final OperationalLinesDao _dao;

  @override
  Future<List<OperationalLine>> getAll({
    int limit = 100,
    int offset = 0,
  }) async {
    final rows = await _dao.getAll(limit: limit, offset: offset);

    return rows
        .map<OperationalLine>(OperationalLineModel.fromDatabase)
        .toList(growable: false);
  }

  @override
  Future<List<OperationalLine>> getActive() async {
    final rows = await _dao.getActive();

    return rows
        .map<OperationalLine>(OperationalLineModel.fromDatabase)
        .toList(growable: false);
  }

  @override
  Future<OperationalLine?> getById(String id) async {
    final row = await _dao.getById(id);

    if (row == null) return null;

    return OperationalLineModel.fromDatabase(row);
  }

  @override
  Future<OperationalLine?> getByCode(String code) async {
    final row = await _dao.getByCode(code);

    if (row == null) return null;

    return OperationalLineModel.fromDatabase(row);
  }

  @override
  Future<int> create(OperationalLine line) {
    final model = OperationalLineModel.fromEntity(line);

    return _dao.create(model.toCompanion());
  }

  @override
  Future<int> update(OperationalLine line) {
    final model = OperationalLineModel.fromEntity(line);

    return _dao.updateLine(model.toCompanion());
  }

  @override
  Future<int> setActive({
    required String id,
    required bool isActive,
    required DateTime updatedAt,
  }) {
    return _dao.setActive(
      id: id,
      isActive: isActive,
      updatedAt: updatedAt.millisecondsSinceEpoch ~/ 1000,
    );
  }

  @override
  Future<int> softDelete({required String id, required DateTime deletedAt}) {
    return _dao.softDelete(
      id: id,
      deletedAt: deletedAt.millisecondsSinceEpoch ~/ 1000,
    );
  }

  @override
  Future<int> countActive() {
    return _dao.countActive();
  }
}
