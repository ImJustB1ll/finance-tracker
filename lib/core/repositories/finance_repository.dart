import 'package:uuid/uuid.dart';

import '../constants/sheet_constants.dart';
import '../models/account_record.dart';
import '../models/budget_record.dart';
import '../models/category_record.dart';
import '../models/debt_record.dart';
import '../models/parsing_helpers.dart';
import '../models/savings_meta_record.dart';
import '../models/sync_queue.dart';
import '../models/tx_record.dart';
import '../services/local_storage_service.dart';
import '../services/sheets_api_service.dart';

/// Summary of one [FinanceRepository.flushQueue] run.
class FlushResult {
  const FlushResult({
    required this.total,
    required this.succeeded,
    required this.failed,
    required this.skipped,
  });

  final int total;
  final int succeeded;
  final int failed;

  /// Items left pending because a stop-the-line error occurred (network,
  /// timeout, auth, rate limit). These were NOT retried and NOT
  /// incremented — they'll pick up where they left off next flush.
  final int skipped;

  bool get allSucceeded => failed == 0 && skipped == 0;
}

/// Orchestrates local-first writes + remote sync.
///
/// Local mutations ([saveTransaction], [deleteAccount], …) write to Hive
/// and enqueue a [SyncQueueItem] — nothing touches the network.
///
/// [flushQueue] pushes pending items to Sheets. [refreshFromRemote] pulls
/// server state, replaces local, and re-applies still-pending local
/// changes so optimistic edits survive a refresh. [syncNow] does both in
/// order.
///
/// The provider (Step 8) owns *when* to call these — on app start, on
/// mutation, on connectivity change, or on a manual Sync Now tap.
class FinanceRepository {
  FinanceRepository({LocalStorageService? storage, SheetsApiService? api})
    : _storage = storage ?? LocalStorageService.instance,
      _api = api ?? SheetsApiService.instance;

  static final FinanceRepository instance = FinanceRepository();

  /// Queue items retried at most this many times before being flagged
  /// [SyncStatus.failed]. User can reset via [retryFailed].
  static const int maxAttempts = 5;

  final LocalStorageService _storage;
  final SheetsApiService _api;

  static const Uuid _uuid = Uuid();

  // ── Action descriptors ──────────────────────────────────────────

  static const Map<String, _ActionDescriptor> _actionMap = {
    // Transactions
    ApiActions.upsertTx: _ActionDescriptor(
      isUpsert: true,
      tab: SheetTabs.transaksi,
      headerOrder: TxFields.headerOrder,
    ),
    ApiActions.deleteTx: _ActionDescriptor(
      isUpsert: false,
      tab: SheetTabs.transaksi,
      headerOrder: TxFields.headerOrder,
    ),
    // Accounts
    ApiActions.upsertAkun: _ActionDescriptor(
      isUpsert: true,
      tab: SheetTabs.masterAkun,
      headerOrder: AccountFields.headerOrder,
    ),
    ApiActions.deleteAkun: _ActionDescriptor(
      isUpsert: false,
      tab: SheetTabs.masterAkun,
      headerOrder: AccountFields.headerOrder,
    ),
    // Categories
    ApiActions.upsertKategori: _ActionDescriptor(
      isUpsert: true,
      tab: SheetTabs.masterKategori,
      headerOrder: CategoryFields.headerOrder,
    ),
    ApiActions.deleteKategori: _ActionDescriptor(
      isUpsert: false,
      tab: SheetTabs.masterKategori,
      headerOrder: CategoryFields.headerOrder,
    ),
    // Debts
    ApiActions.upsertHutang: _ActionDescriptor(
      isUpsert: true,
      tab: SheetTabs.hutangPiutang,
      headerOrder: DebtFields.headerOrder,
    ),
    ApiActions.deleteHutang: _ActionDescriptor(
      isUpsert: false,
      tab: SheetTabs.hutangPiutang,
      headerOrder: DebtFields.headerOrder,
    ),
    // Budgets
    ApiActions.upsertAnggaran: _ActionDescriptor(
      isUpsert: true,
      tab: SheetTabs.anggaran,
      headerOrder: BudgetFields.headerOrder,
    ),
    ApiActions.deleteAnggaran: _ActionDescriptor(
      isUpsert: false,
      tab: SheetTabs.anggaran,
      headerOrder: BudgetFields.headerOrder,
    ),
    // Savings metadata
    ApiActions.upsertSavingsMeta: _ActionDescriptor(
      isUpsert: true,
      tab: SheetTabs.rekeningTabungan,
      headerOrder: SavingsMetaFields.headerOrder,
    ),
    ApiActions.deleteSavingsMeta: _ActionDescriptor(
      isUpsert: false,
      tab: SheetTabs.rekeningTabungan,
      headerOrder: SavingsMetaFields.headerOrder,
    ),
  };

  // ── Local mutations · Transactions ──────────────────────────────

  Future<void> saveTransaction(TransactionRecord tx) async {
    await _storage.putTransaction(tx);
    await _enqueue(
      entityType: SyncEntityTypes.tx,
      entityId: tx.id,
      action: ApiActions.upsertTx,
      payload: tx.toJson(),
    );
  }

  Future<void> deleteTransaction(String id) async {
    await _storage.deleteTransaction(id);
    await _enqueue(
      entityType: SyncEntityTypes.tx,
      entityId: id,
      action: ApiActions.deleteTx,
      payload: {'id': id},
    );
  }

  // ── Local mutations · Accounts ──────────────────────────────────

  Future<void> saveAccount(AccountRecord account) async {
    await _storage.putAccount(account);
    await _enqueue(
      entityType: SyncEntityTypes.akun,
      entityId: account.id,
      action: ApiActions.upsertAkun,
      payload: account.toJson(),
    );
  }

  /// Smart delete per Section 7.3:
  /// - Account referenced by any local transaction → archive (is_active=false)
  /// - Account unused → hard delete + remove linked savings metadata if any
  Future<void> deleteAccount(String id) async {
    final isReferenced = _storage.getAllTransactions().any(
      (tx) => tx.akunAsalId == id || tx.akunTujuanId == id,
    );

    if (isReferenced) {
      final existing = _storage.getAccount(id);
      if (existing == null) return;
      final archived = existing.copyWith(isActive: false);
      await _storage.putAccount(archived);
      await _enqueue(
        entityType: SyncEntityTypes.akun,
        entityId: id,
        action: ApiActions.upsertAkun,
        payload: archived.toJson(),
      );
      return;
    }

    await _storage.deleteAccount(id);
    await _enqueue(
      entityType: SyncEntityTypes.akun,
      entityId: id,
      action: ApiActions.deleteAkun,
      payload: {'id': id},
    );

    // Clean up linked savings metadata (FK cleanup)
    final meta = _storage.getSavingsMetaByAkunId(id);
    if (meta != null) {
      await _storage.deleteSavingsMeta(meta.id);
      await _enqueue(
        entityType: SyncEntityTypes.savingsMeta,
        entityId: meta.id,
        action: ApiActions.deleteSavingsMeta,
        payload: {'id': meta.id},
      );
    }
  }

  // ── Local mutations · Categories ────────────────────────────────

  Future<void> saveCategory(CategoryRecord category) async {
    await _storage.putCategory(category);
    await _enqueue(
      entityType: SyncEntityTypes.kategori,
      entityId: category.id,
      action: ApiActions.upsertKategori,
      payload: category.toJson(),
    );
  }

  /// Smart delete per Section 7.3 — referenced by a transaction OR a
  /// budget → archive; otherwise hard delete.
  Future<void> deleteCategory(String id) async {
    final referencedByTx = _storage.getAllTransactions().any(
      (tx) => tx.kategoriId == id,
    );
    final referencedByBudget = _storage.getAllBudgets().any(
      (b) => b.kategoriId == id,
    );

    if (referencedByTx || referencedByBudget) {
      final existing = _storage.getCategory(id);
      if (existing == null) return;
      final archived = existing.copyWith(isActive: false);
      await _storage.putCategory(archived);
      await _enqueue(
        entityType: SyncEntityTypes.kategori,
        entityId: id,
        action: ApiActions.upsertKategori,
        payload: archived.toJson(),
      );
      return;
    }

    await _storage.deleteCategory(id);
    await _enqueue(
      entityType: SyncEntityTypes.kategori,
      entityId: id,
      action: ApiActions.deleteKategori,
      payload: {'id': id},
    );
  }

  // ── Local mutations · Debts ─────────────────────────────────────

  Future<void> saveDebt(DebtRecord debt) async {
    await _storage.putDebt(debt);
    await _enqueue(
      entityType: SyncEntityTypes.hutang,
      entityId: debt.id,
      action: ApiActions.upsertHutang,
      payload: debt.toJson(),
    );
  }

  Future<void> deleteDebt(String id) async {
    await _storage.deleteDebt(id);
    await _enqueue(
      entityType: SyncEntityTypes.hutang,
      entityId: id,
      action: ApiActions.deleteHutang,
      payload: {'id': id},
    );
  }

  // ── Local mutations · Budgets ───────────────────────────────────

  Future<void> saveBudget(BudgetRecord budget) async {
    await _storage.putBudget(budget);
    await _enqueue(
      entityType: SyncEntityTypes.anggaran,
      entityId: budget.id,
      action: ApiActions.upsertAnggaran,
      payload: budget.toJson(),
    );
  }

  Future<void> deleteBudget(String id) async {
    await _storage.deleteBudget(id);
    await _enqueue(
      entityType: SyncEntityTypes.anggaran,
      entityId: id,
      action: ApiActions.deleteAnggaran,
      payload: {'id': id},
    );
  }

  // ── Local mutations · Savings metadata ──────────────────────────

  Future<void> saveSavingsMeta(SavingsMetaRecord meta) async {
    await _storage.putSavingsMeta(meta);
    await _enqueue(
      entityType: SyncEntityTypes.savingsMeta,
      entityId: meta.id,
      action: ApiActions.upsertSavingsMeta,
      payload: meta.toJson(),
    );
  }

  Future<void> deleteSavingsMeta(String id) async {
    await _storage.deleteSavingsMeta(id);
    await _enqueue(
      entityType: SyncEntityTypes.savingsMeta,
      entityId: id,
      action: ApiActions.deleteSavingsMeta,
      payload: {'id': id},
    );
  }

  // ── Flush pending queue ─────────────────────────────────────────

  /// Pushes every pending [SyncQueueItem] to Sheets.
  ///
  /// Processing rules:
  /// - Upsert actions: find row by ID → update or append
  /// - Delete actions: find row by ID → delete (silently succeeds if already gone)
  /// - On success: queue item deleted
  /// - On individual error: item's `attempts++` + `lastError` saved;
  ///   flagged [SyncStatus.failed] once `attempts >= maxAttempts`
  /// - On stop-the-line error (network/timeout/auth/rate-limit): current
  ///   item marked failed, remaining items **skipped** (left pending, not
  ///   incremented) so they don't burn attempts against a dead connection
  Future<FlushResult> flushQueue({required String spreadsheetId}) async {
    final pending = _storage.getPendingQueue();
    var succeeded = 0;
    var failed = 0;
    var skipped = 0;

    for (final item in pending) {
      if (item.attempts >= maxAttempts) {
        // Should already be flagged failed by _recordFailure — skip.
        skipped++;
        continue;
      }

      try {
        await _dispatchQueueItem(item, spreadsheetId);
        await _storage.deleteQueueItem(item.id);
        succeeded++;
      } on SheetsApiException catch (e) {
        await _recordFailure(item, e);
        failed++;
        if (_isStopTheLineError(e)) {
          // Remaining items: leave untouched (pending, attempts unchanged)
          final remaining = pending.length - succeeded - failed;
          skipped += remaining;
          break;
        }
      } catch (e) {
        await _recordFailure(item, SheetsApiException(e.toString()));
        failed++;
      }
    }

    return FlushResult(
      total: pending.length,
      succeeded: succeeded,
      failed: failed,
      skipped: skipped,
    );
  }

  // ── Remote refresh ──────────────────────────────────────────────

  /// Pulls the current server snapshot, replaces local Hive state, then
  /// re-applies still-pending local queue items on top so optimistic
  /// edits aren't lost.
  Future<void> refreshFromRemote({required String spreadsheetId}) async {
    final snapshot = await _api.fetchAll(spreadsheetId);

    final transactions = snapshot.transaksi
        .map(
          (r) => TransactionRecord.fromJson(rowToMap(r, TxFields.headerOrder)),
        )
        .toList();
    final accounts = snapshot.akun
        .map(
          (r) => AccountRecord.fromJson(rowToMap(r, AccountFields.headerOrder)),
        )
        .toList();
    final categories = snapshot.kategori
        .map(
          (r) =>
              CategoryRecord.fromJson(rowToMap(r, CategoryFields.headerOrder)),
        )
        .toList();
    final debts = snapshot.hutang
        .map((r) => DebtRecord.fromJson(rowToMap(r, DebtFields.headerOrder)))
        .toList();
    final budgets = snapshot.anggaran
        .map(
          (r) => BudgetRecord.fromJson(rowToMap(r, BudgetFields.headerOrder)),
        )
        .toList();
    final savingsMeta = snapshot.tabunganMeta
        .map(
          (r) => SavingsMetaRecord.fromJson(
            rowToMap(r, SavingsMetaFields.headerOrder),
          ),
        )
        .toList();

    await _storage.replaceAll(
      transactions: transactions,
      accounts: accounts,
      categories: categories,
      debts: debts,
      budgets: budgets,
      savingsMeta: savingsMeta,
    );

    await _reapplyPending();
  }

  /// Convenience — push pending changes, then pull the merged server state.
  ///
  /// Call this on app start, on connectivity restored, on manual Sync Now.
  Future<FlushResult> syncNow({required String spreadsheetId}) async {
    final result = await flushQueue(spreadsheetId: spreadsheetId);
    await refreshFromRemote(spreadsheetId: spreadsheetId);
    return result;
  }

  // ── Retry failed ────────────────────────────────────────────────

  /// Resets every [SyncStatus.failed] item back to pending so the next
  /// [flushQueue] tries again. User-triggered (Settings "Retry failed").
  Future<void> retryFailed() async {
    for (final item in _storage.getAllQueueItems()) {
      if (item.status == SyncStatus.failed) {
        await _storage.updateQueueItem(
          item.copyWith(
            attempts: 0,
            status: SyncStatus.pending,
            clearLastError: true,
          ),
        );
      }
    }
  }

  // ── Internals ───────────────────────────────────────────────────

  Future<void> _enqueue({
    required String entityType,
    required String entityId,
    required String action,
    required Map<String, dynamic> payload,
  }) async {
    final item = SyncQueueItem(
      id: _uuid.v4(),
      entityType: entityType,
      entityId: entityId,
      action: action,
      payload: payload,
      createdAt: DateTime.now(),
    );
    await _storage.enqueue(item);
  }

  Future<void> _recordFailure(SyncQueueItem item, SheetsApiException e) async {
    final nextAttempts = item.attempts + 1;
    final nextStatus = nextAttempts >= maxAttempts
        ? SyncStatus.failed
        : SyncStatus.pending;
    await _storage.updateQueueItem(
      item.copyWith(
        attempts: nextAttempts,
        lastError: e.message,
        status: nextStatus,
      ),
    );
  }

  Future<void> _dispatchQueueItem(
    SyncQueueItem item,
    String spreadsheetId,
  ) async {
    final descriptor = _actionMap[item.action];
    if (descriptor == null) {
      throw SheetsApiException(
        'Unknown sync action: ${item.action}',
        code: 'unknown_action',
      );
    }

    if (descriptor.isUpsert) {
      await _upsert(
        item,
        spreadsheetId,
        descriptor.tab,
        descriptor.headerOrder,
      );
    } else {
      await _delete(item, spreadsheetId, descriptor.tab);
    }
  }

  Future<void> _upsert(
    SyncQueueItem item,
    String spreadsheetId,
    String tab,
    List<String> headerOrder,
  ) async {
    final rowIndex = await _api.findRowIndexById(
      spreadsheetId: spreadsheetId,
      tab: tab,
      id: item.entityId,
    );
    final row = _rowFromPayload(item.payload, headerOrder);

    if (rowIndex != null) {
      await _api.updateRow(
        spreadsheetId: spreadsheetId,
        tab: tab,
        rowIndex: rowIndex,
        row: row,
      );
    } else {
      await _api.appendRow(spreadsheetId: spreadsheetId, tab: tab, row: row);
    }
  }

  Future<void> _delete(
    SyncQueueItem item,
    String spreadsheetId,
    String tab,
  ) async {
    final rowIndex = await _api.findRowIndexById(
      spreadsheetId: spreadsheetId,
      tab: tab,
      id: item.entityId,
    );
    if (rowIndex == null) return; // Already gone — idempotent
    await _api.deleteRow(
      spreadsheetId: spreadsheetId,
      tab: tab,
      rowIndex: rowIndex,
    );
  }

  /// Payload map → row array in `*Fields.headerOrder` sequence.
  /// Missing keys default to `''` — Sheets treats that as empty.
  List<dynamic> _rowFromPayload(
    Map<String, dynamic> payload,
    List<String> headerOrder,
  ) {
    return headerOrder.map((key) => payload[key] ?? '').toList();
  }

  bool _isStopTheLineError(SheetsApiException e) {
    return const {
      'network',
      'timeout',
      'auth_expired',
      'not_authenticated',
      'session_expired',
      'rate_limited',
    }.contains(e.code);
  }

  /// Re-applies still-pending queue items to Hive after a refresh, so
  /// optimistic local edits aren't blown away by the server snapshot.
  Future<void> _reapplyPending() async {
    for (final item in _storage.getPendingQueue()) {
      await _reapplyPendingItem(item);
    }
  }

  Future<void> _reapplyPendingItem(SyncQueueItem item) async {
    switch (item.entityType) {
      case SyncEntityTypes.tx:
        if (item.action == ApiActions.deleteTx) {
          await _storage.deleteTransaction(item.entityId);
        } else {
          await _storage.putTransaction(
            TransactionRecord.fromJson(item.payload),
          );
        }
        break;

      case SyncEntityTypes.akun:
        if (item.action == ApiActions.deleteAkun) {
          await _storage.deleteAccount(item.entityId);
        } else {
          await _storage.putAccount(AccountRecord.fromJson(item.payload));
        }
        break;

      case SyncEntityTypes.kategori:
        if (item.action == ApiActions.deleteKategori) {
          await _storage.deleteCategory(item.entityId);
        } else {
          await _storage.putCategory(CategoryRecord.fromJson(item.payload));
        }
        break;

      case SyncEntityTypes.hutang:
        if (item.action == ApiActions.deleteHutang) {
          await _storage.deleteDebt(item.entityId);
        } else {
          await _storage.putDebt(DebtRecord.fromJson(item.payload));
        }
        break;

      case SyncEntityTypes.anggaran:
        if (item.action == ApiActions.deleteAnggaran) {
          await _storage.deleteBudget(item.entityId);
        } else {
          await _storage.putBudget(BudgetRecord.fromJson(item.payload));
        }
        break;

      case SyncEntityTypes.savingsMeta:
        if (item.action == ApiActions.deleteSavingsMeta) {
          await _storage.deleteSavingsMeta(item.entityId);
        } else {
          await _storage.putSavingsMeta(
            SavingsMetaRecord.fromJson(item.payload),
          );
        }
        break;
    }
  }
}

class _ActionDescriptor {
  const _ActionDescriptor({
    required this.isUpsert,
    required this.tab,
    required this.headerOrder,
  });

  final bool isUpsert;
  final String tab;
  final List<String> headerOrder;
}
