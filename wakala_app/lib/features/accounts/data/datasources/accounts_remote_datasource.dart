class AccountsRemoteDatasource {
  const AccountsRemoteDatasource({required this.fetchAccounts});

  final Future<List<Map<String, dynamic>>> Function({
    required bool forceRefresh,
  })
  fetchAccounts;

  Future<List<Map<String, dynamic>>> getAccounts({bool forceRefresh = false}) {
    return fetchAccounts(forceRefresh: forceRefresh);
  }
}
