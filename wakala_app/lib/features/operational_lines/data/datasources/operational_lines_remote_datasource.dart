class OperationalLinesRemoteDatasource {
  OperationalLinesRemoteDatasource({required this.fetchOperationalLines});

  final Future<List<Map<String, dynamic>>> Function({
    required bool forceRefresh,
  })
  fetchOperationalLines;

  Future<List<Map<String, dynamic>>> getOperationalLines({
    bool forceRefresh = false,
  }) {
    return fetchOperationalLines(forceRefresh: forceRefresh);
  }
}
