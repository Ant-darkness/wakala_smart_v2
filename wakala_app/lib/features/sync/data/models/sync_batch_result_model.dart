class SyncItemResultModel {
  const SyncItemResultModel({
    required this.id,
    required this.status,
    this.error,
  });

  final String id;
  final String status;
  final String? error;

  factory SyncItemResultModel.fromJson(Map<String, dynamic> json) {
    return SyncItemResultModel(
      id: (json['id'] ?? json['operation_id'] ?? '').toString(),
      status: (json['status'] ?? 'ACKNOWLEDGED').toString().toUpperCase(),
      error: json['error']?.toString() ?? json['message']?.toString(),
    );
  }
}

class SyncPushResultModel {
  const SyncPushResultModel({required this.results, this.serverVersion});

  final List<SyncItemResultModel> results;
  final String? serverVersion;

  factory SyncPushResultModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];

    final results = rawResults is List
        ? rawResults
              .whereType<Map>()
              .map(
                (item) => SyncItemResultModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <SyncItemResultModel>[];

    return SyncPushResultModel(
      results: results,
      serverVersion: json['server_version']?.toString(),
    );
  }
}

class SyncPullResultModel {
  const SyncPullResultModel({
    required this.items,
    this.nextCursor,
    this.serverVersion,
    this.hasMore = false,
  });

  final List<Map<String, dynamic>> items;
  final String? nextCursor;
  final String? serverVersion;
  final bool hasMore;

  factory SyncPullResultModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['changes'];

    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList()
        : <Map<String, dynamic>>[];

    return SyncPullResultModel(
      items: items,
      nextCursor: json['next_cursor']?.toString() ?? json['cursor']?.toString(),
      serverVersion: json['server_version']?.toString(),
      hasMore: json['has_more'] == true,
    );
  }
}
