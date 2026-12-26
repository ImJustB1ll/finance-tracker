import 'package:hive_ce_flutter/hive_flutter.dart';

import '../constants/hive_boxes.dart';
import '../models/account_record.dart';
import '../models/budget_record.dart';
import '../models/category_record.dart';
import '../models/debt_record.dart';
import '../models/savings_meta_record.dart';
import '../models/sync_queue.dart';
import '../models/tx_record.dart';

/// Hive CE storage layer.
///
/// Pure storage: no sync logic, no balance math, no business rules.
/// The repository (Step 7) orchestrates local write + queue enqueue;
/// the provider (Step 8) reads boxes and subscribes to their streams.
///
/// ### Lifecycle
/// ```dart
/// // main.dart (platform init first — see main.dart below)
/// await Hive.initFlutter();
/// await LocalStorageService.instance.init();
/// ```
///
/// ### Type IDs (do not reuse — Hive requires stability across versions)
/// 0 TransactionRecord · 1 AccountRecord · 2 CategoryRecord ·
/// 3 DebtRecord · 4 BudgetRecord · 5 SavingsMetaRecord · 6 SyncQueueItem
/// 10 TxType · 11 AccountType · 12 CategoryType ·
/// 13 DebtType · 14 DebtStatus · 15 SyncStatus
class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  bool _initialized = false;
  bool get isInitialized => _initialized;

  late Box<TransactionRecord> _transactionsBox;
  late Box<AccountRecord> _accountsBox;
  late Box<CategoryRecord> _categoriesBox;
  late Box<DebtRecord> _debtsBox;
  late Box<BudgetRecord> _budgetsBox;
  late Box<SavingsMetaRecord> _savingsMetaBox;
  late Box<SyncQueueItem> _syncQueueBox;

  // ── Init ───────────────────────────────────────────────────────

  /// Registers Hive adapters and opens all boxes.
  ///
  /// Assumes `Hive.initFlutter()` (or `Hive.init(path)` in tests) has
  /// already been called by the caller — main.dart does it before this.
  Future<void> init() async {
    if (_initialized && _allBoxesOpen()) return;

    _registerAdapters();
    await _openBoxes();
    _initialized = true;
  }

  /// True when every box the service owns is currently open.
  /// Used by [init] to detect the case where Hive was closed externally
  /// (e.g. test teardown) — in that scenario [_initialized] is stale and
  /// the boxes need reopening.
  bool _allBoxesOpen() {
    return Hive.isBoxOpen(HiveBoxes.transactions) &&
        Hive.isBoxOpen(HiveBoxes.accounts) &&
        Hive.isBoxOpen(HiveBoxes.categories) &&
        Hive.isBoxOpen(HiveBoxes.debts) &&
        Hive.isBoxOpen(HiveBoxes.budgets) &&
        Hive.isBoxOpen(HiveBoxes.savingsMeta) &&
        Hive.isBoxOpen(HiveBoxes.syncQueue);
  }

  void _registerAdapters() {
    // Models
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TransactionRecordAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(AccountRecordAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(CategoryRecordAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(DebtRecordAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(BudgetRecordAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(SavingsMetaRecordAdapter());
    }
    if (!Hive.isAdapterRegistered(6)) {
      Hive.registerAdapter(SyncQueueItemAdapter());
    }
    // Enums
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(TxTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(11)) {
      Hive.registerAdapter(AccountTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(12)) {
      Hive.registerAdapter(CategoryTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(13)) {
      Hive.registerAdapter(DebtTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(14)) {
      Hive.registerAdapter(DebtStatusAdapter());
    }
    if (!Hive.isAdapterRegistered(15)) {
      Hive.registerAdapter(SyncStatusAdapter());
    }
  }

  Future<void> _openBoxes() async {
    _transactionsBox = await Hive.openBox<TransactionRecord>(
      HiveBoxes.transactions,
    );
    _accountsBox = await Hive.openBox<AccountRecord>(HiveBoxes.accounts);
    _categoriesBox = await Hive.openBox<CategoryRecord>(HiveBoxes.categories);
    _debtsBox = await Hive.openBox<DebtRecord>(HiveBoxes.debts);
    _budgetsBox = await Hive.openBox<BudgetRecord>(HiveBoxes.budgets);
    _savingsMetaBox = await Hive.openBox<SavingsMetaRecord>(
      HiveBoxes.savingsMeta,
    );
    _syncQueueBox = await Hive.openBox<SyncQueueItem>(HiveBoxes.syncQueue);
  }

  // ── Box accessors (for Provider to watch changes) ──────────────

  Box<TransactionRecord> get transactionsBox => _transactionsBox;
  Box<AccountRecord> get accountsBox => _accountsBox;
  Box<CategoryRecord> get categoriesBox => _categoriesBox;
  Box<DebtRecord> get debtsBox => _debtsBox;
  Box<BudgetRecord> get budgetsBox => _budgetsBox;
  Box<SavingsMetaRecord> get savingsMetaBox => _savingsMetaBox;
  Box<SyncQueueItem> get syncQueueBox => _syncQueueBox;

  // ── Transactions ───────────────────────────────────────────────

  List<TransactionRecord> getAllTransactions() =>
      _transactionsBox.values.toList(growable: false);

  TransactionRecord? getTransaction(String id) => _transactionsBox.get(id);

  Future<void> putTransaction(TransactionRecord tx) =>
      _transactionsBox.put(tx.id, tx);

  Future<void> deleteTransaction(String id) => _transactionsBox.delete(id);

  // ── Accounts ───────────────────────────────────────────────────

  List<AccountRecord> getAllAccounts() =>
      _accountsBox.values.toList(growable: false);

  AccountRecord? getAccount(String id) => _accountsBox.get(id);

  Future<void> putAccount(AccountRecord account) =>
      _accountsBox.put(account.id, account);

  Future<void> deleteAccount(String id) => _accountsBox.delete(id);

  // ── Categories ─────────────────────────────────────────────────

  List<CategoryRecord> getAllCategories() =>
      _categoriesBox.values.toList(growable: false);

  CategoryRecord? getCategory(String id) => _categoriesBox.get(id);

  Future<void> putCategory(CategoryRecord category) =>
      _categoriesBox.put(category.id, category);

  Future<void> deleteCategory(String id) => _categoriesBox.delete(id);

  // ── Debts / Receivables ────────────────────────────────────────

  List<DebtRecord> getAllDebts() => _debtsBox.values.toList(growable: false);

  DebtRecord? getDebt(String id) => _debtsBox.get(id);

  Future<void> putDebt(DebtRecord debt) => _debtsBox.put(debt.id, debt);

  Future<void> deleteDebt(String id) => _debtsBox.delete(id);

  // ── Budgets ────────────────────────────────────────────────────

  List<BudgetRecord> getAllBudgets() =>
      _budgetsBox.values.toList(growable: false);

  BudgetRecord? getBudget(String id) => _budgetsBox.get(id);

  Future<void> putBudget(BudgetRecord budget) =>
      _budgetsBox.put(budget.id, budget);

  Future<void> deleteBudget(String id) => _budgetsBox.delete(id);

  // ── Savings metadata ───────────────────────────────────────────

  List<SavingsMetaRecord> getAllSavingsMeta() =>
      _savingsMetaBox.values.toList(growable: false);

  SavingsMetaRecord? getSavingsMeta(String id) => _savingsMetaBox.get(id);

  /// Returns the metadata row for a given account, or null if the
  /// account isn't flagged as savings.
  SavingsMetaRecord? getSavingsMetaByAkunId(String akunId) {
    for (final meta in _savingsMetaBox.values) {
      if (meta.akunId == akunId) return meta;
    }
    return null;
  }

  Future<void> putSavingsMeta(SavingsMetaRecord meta) =>
      _savingsMetaBox.put(meta.id, meta);

  Future<void> deleteSavingsMeta(String id) => _savingsMetaBox.delete(id);

  // ── Sync queue ─────────────────────────────────────────────────

  Future<void> enqueue(SyncQueueItem item) => _syncQueueBox.put(item.id, item);

  Future<void> updateQueueItem(SyncQueueItem item) =>
      _syncQueueBox.put(item.id, item);

  Future<void> deleteQueueItem(String id) => _syncQueueBox.delete(id);

  /// Pending items, oldest first — the order the flusher should process.
  List<SyncQueueItem> getPendingQueue() {
    final pending =
        _syncQueueBox.values
            .where((i) => i.status == SyncStatus.pending)
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return pending;
  }

  List<SyncQueueItem> getAllQueueItems() =>
      _syncQueueBox.values.toList(growable: false);

  // ── Bulk replace (used after fetch_all) ────────────────────────

  /// Replaces the contents of every data box with the server snapshot.
  /// Does NOT touch the sync queue — pending mutations must survive a
  /// refresh (the repository re-applies them on top, see Step 7).
  Future<void> replaceAll({
    required List<TransactionRecord> transactions,
    required List<AccountRecord> accounts,
    required List<CategoryRecord> categories,
    required List<DebtRecord> debts,
    required List<BudgetRecord> budgets,
    required List<SavingsMetaRecord> savingsMeta,
  }) async {
    await _transactionsBox.clear();
    await _transactionsBox.putAll({for (final t in transactions) t.id: t});

    await _accountsBox.clear();
    await _accountsBox.putAll({for (final a in accounts) a.id: a});

    await _categoriesBox.clear();
    await _categoriesBox.putAll({for (final c in categories) c.id: c});

    await _debtsBox.clear();
    await _debtsBox.putAll({for (final d in debts) d.id: d});

    await _budgetsBox.clear();
    await _budgetsBox.putAll({for (final b in budgets) b.id: b});

    await _savingsMetaBox.clear();
    await _savingsMetaBox.putAll({for (final m in savingsMeta) m.id: m});
  }

  // ── Wipe (Disconnect & wipe local cache) ───────────────────────

  /// Closes and deletes every Hive box, then reopens them empty so the
  /// service stays usable. Called by Disconnect & wipe in Settings and
  /// by test teardown.
  Future<void> wipeAll() async {
    if (_initialized) {
      await _closeAllBoxes();
    }

    for (final name in HiveBoxes.all) {
      await Hive.deleteBoxFromDisk(name);
    }

    await _openBoxes();
    _initialized = true;
  }

  /// Closes every box using its typed reference. Do NOT use
  /// `Hive.box(name)` here — it returns `Box<dynamic>` and hive_ce
  /// rejects it when the box was opened with a specific model type.
  Future<void> _closeAllBoxes() async {
    if (_transactionsBox.isOpen) await _transactionsBox.close();
    if (_accountsBox.isOpen) await _accountsBox.close();
    if (_categoriesBox.isOpen) await _categoriesBox.close();
    if (_debtsBox.isOpen) await _debtsBox.close();
    if (_budgetsBox.isOpen) await _budgetsBox.close();
    if (_savingsMetaBox.isOpen) await _savingsMetaBox.close();
    if (_syncQueueBox.isOpen) await _syncQueueBox.close();
  }
}
