import '../models/debt_model.dart';

class DebtsRemoteDatasource {
  DebtsRemoteDatasource({required this.fetchDebtors});

  final Future<List<Map<String, dynamic>>> Function({
    required bool forceRefresh,
  })
  fetchDebtors;

  Future<List<DebtModel>> getDebtors({bool forceRefresh = false}) async {
    final records = await fetchDebtors(forceRefresh: forceRefresh);

    return records.map(DebtModel.fromJson).toList();
  }
}
