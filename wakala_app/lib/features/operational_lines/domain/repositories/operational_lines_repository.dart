import '../entities/operational_line.dart';

abstract interface class OperationalLinesRepository {
  Future<List<OperationalLine>> getAll({int limit = 100, int offset = 0});

  Future<List<OperationalLine>> getActive();

  Future<OperationalLine?> getById(String id);

  Future<OperationalLine?> getByCode(String code);

  Future<int> create(OperationalLine line);

  Future<int> update(OperationalLine line);

  Future<int> setActive({
    required String id,
    required bool isActive,
    required DateTime updatedAt,
  });

  Future<int> softDelete({required String id, required DateTime deletedAt});

  Future<int> countActive();
}
