import 'dart:convert';

import 'sync_status.dart';

class SyncOperation {
  const SyncOperation({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
    required this.status,
    required this.attempts,
    required this.createdAt,
    required this.updatedAt,
    this.nextRetryAt,
    this.lastError,
  });

  final String id;
  final String entityType;
  final String entityId;
  final String operation;
  final Map<String, dynamic> payload;
  final SyncStatus status;
  final int attempts;
  final int createdAt;
  final int updatedAt;
  final int? nextRetryAt;
  final String? lastError;

  factory SyncOperation.fromJson(Map<String, dynamic> json) {
    final rawPayload = json['payload'];

    Map<String, dynamic> parsedPayload;

    if (rawPayload is Map<String, dynamic>) {
      parsedPayload = rawPayload;
    } else if (rawPayload is Map) {
      parsedPayload = Map<String, dynamic>.from(rawPayload);
    } else if (rawPayload is String) {
      final decoded = jsonDecode(rawPayload);
      parsedPayload = decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{};
    } else {
      parsedPayload = <String, dynamic>{};
    }

    return SyncOperation(
      id: json['id'] as String,
      entityType: json['entity_type'] as String,
      entityId: json['entity_id'] as String,
      operation: json['operation'] as String,
      payload: parsedPayload,
      status: SyncStatus.fromString(json['status'] as String?),
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
      createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
      updatedAt: (json['updated_at'] as num?)?.toInt() ?? 0,
      nextRetryAt: (json['next_retry_at'] as num?)?.toInt(),
      lastError: json['last_error'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'entity_type': entityType,
      'entity_id': entityId,
      'operation': operation,
      'payload': payload,
      'status': status.value,
      'attempts': attempts,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'next_retry_at': nextRetryAt,
      'last_error': lastError,
    };
  }

  SyncOperation copyWith({
    SyncStatus? status,
    int? attempts,
    int? updatedAt,
    int? nextRetryAt,
    String? lastError,
    bool clearNextRetryAt = false,
    bool clearLastError = false,
  }) {
    return SyncOperation(
      id: id,
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      payload: payload,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      nextRetryAt: clearNextRetryAt ? null : nextRetryAt ?? this.nextRetryAt,
      lastError: clearLastError ? null : lastError ?? this.lastError,
    );
  }
}
