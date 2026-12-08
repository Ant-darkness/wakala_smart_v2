import '../models/transaction_model.dart';

class TransactionsRemoteDatasource {
  TransactionsRemoteDatasource({required this._fetchTransactions});

  final Future<List<Map<String, dynamic>>> Function({
    required bool forceRefresh,
  })
  _fetchTransactions;

  Future<List<TransactionModel>> getTransactions({
    bool forceRefresh = false,
  }) async {
    final response = await _fetchTransactions(forceRefresh: forceRefresh);

    return response.map(TransactionModel.fromJson).toList(growable: false);
  }
}
