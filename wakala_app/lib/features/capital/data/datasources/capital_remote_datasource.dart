class CapitalRemoteDatasource {
  const CapitalRemoteDatasource({
    required this.fetchMasterCapitals,
    required this.fetchCapitalMovements,
    required this.fetchCapitalInjections,
    required this.fetchLipaFeeRules,
  });

  final Future<List<Map<String, dynamic>>> Function({
    required bool forceRefresh,
  })
  fetchMasterCapitals;

  final Future<List<Map<String, dynamic>>> Function({
    required bool forceRefresh,
  })
  fetchCapitalMovements;

  final Future<List<Map<String, dynamic>>> Function({
    required bool forceRefresh,
  })
  fetchCapitalInjections;

  final Future<List<Map<String, dynamic>>> Function({
    required bool forceRefresh,
  })
  fetchLipaFeeRules;

  Future<List<Map<String, dynamic>>> getMasterCapitals({
    bool forceRefresh = false,
  }) {
    return fetchMasterCapitals(forceRefresh: forceRefresh);
  }

  Future<List<Map<String, dynamic>>> getCapitalMovements({
    bool forceRefresh = false,
  }) {
    return fetchCapitalMovements(forceRefresh: forceRefresh);
  }

  Future<List<Map<String, dynamic>>> getCapitalInjections({
    bool forceRefresh = false,
  }) {
    return fetchCapitalInjections(forceRefresh: forceRefresh);
  }

  Future<List<Map<String, dynamic>>> getLipaFeeRules({
    bool forceRefresh = false,
  }) {
    return fetchLipaFeeRules(forceRefresh: forceRefresh);
  }
}
