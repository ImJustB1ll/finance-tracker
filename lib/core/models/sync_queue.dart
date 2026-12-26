import 'package:hive_ce_flutter/hive_ce_flutter.dart';

part 'sync_queue.g.dart';

@HiveType(typeId: 15)
enum SyncStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  synced,
  @HiveField(2)
  failed,
}

/// One queued mutation waiting to be POSTed to Apps Script.
///
/// - [entityType]: `tx` | `akun` | `kategori` | `hutang` | `anggaran` | `savings_meta`
/// - [action]: one of [ApiActions] (e.g. `create_tx`, `upsert_akun`)
/// - [payload]: the JSON body sent to Code.gs under `data`
@HiveType(typeId: 6)
class SyncQueueItem extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String entityType;

  @HiveField(2)
  final String entityId;

  @HiveField(3)
  final String action;

  @HiveField(4)
  final Map<String, dynamic> payload;

  @HiveField(5)
  final SyncStatus status;

  @HiveField(6)
  final int attempts;

  @HiveField(7)
  final String? lastError;

  @HiveField(8)
  final DateTime createdAt;

  SyncQueueItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.payload,
    this.status = SyncStatus.pending,
    this.attempts = 0,
    this.lastError,
    required this.createdAt,
  });

  SyncQueueItem copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? action,
    Map<String, dynamic>? payload,
    SyncStatus? status,
    int? attempts,
    String? lastError,
    bool clearLastError = false,
    DateTime? createdAt,
  }) {
    return SyncQueueItem(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      action: action ?? this.action,
      payload: payload ?? this.payload,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      lastError: clearLastError ? null : (lastError ?? this.lastError),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
