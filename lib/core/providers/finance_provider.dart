import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../models/account_record.dart';
import '../models/budget_record.dart';
import '../models/category_record.dart';
import '../models/debt_record.dart';
import '../models/savings_meta_record.dart';
import '../models/sync_queue.dart';
import '../models/tx_record.dart';
import '../repositories/finance_repository.dart';
import '../services/local_storage_service.dart';
import '../services/secure_config_service.dart';
import '../utils/balance_calculator.dart';

/// A savings account view — account + metadata + computed balance.
class SavingsAccountView {
  const SavingsAccountView({
    required this.account,
    required this.meta,
    required this.balance,
  });

  final AccountRecord account;
  final SavingsMetaRecord meta;
  final double balance;

  double? get targetAmount => meta.nominalTarget;

  bool get hasTarget => meta.hasTarget;

  bool get isTargetReached => hasTarget && balance >= targetAmount!;

  double get targetProgress {
    if (!hasTarget || targetAmount! <= 0) return 0;
    return (balance / targetAmount!).clamp(0.0, 1.0);
  }

  double get targetRemaining {
    if (!hasTarget) return 0;
    return (targetAmount! - balance).clamp(0.0, targetAmount!);
  }
}

/// A budget row paired with its category and actual monthly spend.
class BudgetProgress {
  const BudgetProgress({
    required this.budget,
    this.category,
    required this.spent,
  });

  final BudgetRecord budget;
  final CategoryRecord? category;
  final double spent;

  double get ratio =>
      budget.nominalRencana > 0 ? spent / budget.nominalRencana : 0;

  double get remaining =>
      (budget.nominalRencana - spent).clamp(0.0, budget.nominalRencana);
}

/// Reactive state for the whole app.
///
/// Mirrors Hive boxes into in-memory lists, recomputes derived values on
/// notify, and thin-wraps [FinanceRepository] CRUD methods so the UI can
/// simply call `context.read<FinanceProvider>().saveTransaction(...)`.
///
/// ### Lifecycle
/// ```dart
/// // main.dart or StartupGate
/// final provider = FinanceProvider();
/// await provider.bootstrap();
/// ```
/// `bootstrap` reloads lists from Hive, subscribes to box change streams,
/// reads the spreadsheet ID, and (when connected) fires an initial sync
/// in the background.
///
/// ### Sync state
/// - [isSyncing] — true during a flush/refresh cycle
/// - [lastSyncAt] — timestamp of the last successful sync
/// - [lastError] — last error message, or null when healthy
/// - [pendingCount] / [failedCount] — queue depth for a status pill
class FinanceProvider extends ChangeNotifier {
  FinanceProvider({
    FinanceRepository? repository,
    SecureConfigService? config,
    LocalStorageService? storage,
  }) : _repo = repository ?? FinanceRepository.instance,
       _config = config ?? SecureConfigService(),
       _storage = storage ?? LocalStorageService.instance;

  final FinanceRepository _repo;
  final SecureConfigService _config;
  final LocalStorageService _storage;

  static const Duration _reloadDebounce = Duration(milliseconds: 16);
  static const Duration _flushDebounce = Duration(milliseconds: 500);

  // ── State ───────────────────────────────────────────────────────

  List<AccountRecord> _accounts = const [];
  List<TransactionRecord> _transactions = const [];
  List<CategoryRecord> _categories = const [];
  List<DebtRecord> _debts = const [];
  List<BudgetRecord> _budgets = const [];
  List<SavingsMetaRecord> _savingsMeta = const [];
  List<SyncQueueItem> _syncQueue = const [];

  String? _spreadsheetId;
  bool _bootstrapped = false;
  bool _isSyncing = false;
  bool _disposed = false;
  DateTime? _lastSyncAt;
  String? _lastError;

  // ── Subscriptions / timers ─────────────────────────────────────

  final List<StreamSubscription<dynamic>> _boxSubs = [];
  Timer? _reloadTimer;
  Timer? _flushTimer;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _isOnline = true;

  // ── Public list getters (unmodifiable) ─────────────────────────

  List<AccountRecord> get accounts => UnmodifiableListView(_accounts);
  List<TransactionRecord> get transactions =>
      UnmodifiableListView(_transactions);
  List<CategoryRecord> get categories => UnmodifiableListView(_categories);
  List<CategoryRecord> get activeExpenseCategories => _categories
      .where((c) => c.isActive && c.tipe == CategoryType.pengeluaran)
      .toList(growable: false);
  List<DebtRecord> get debts => UnmodifiableListView(_debts);
  List<BudgetRecord> get budgets => UnmodifiableListView(_budgets);
  List<SavingsMetaRecord> get savingsMeta => UnmodifiableListView(_savingsMeta);

  // ── Public sync-state getters ──────────────────────────────────

  bool get isBootstrapped => _bootstrapped;
  bool get isConnected => _spreadsheetId != null;
  bool get isSyncing => _isSyncing;
  String? get spreadsheetId => _spreadsheetId;
  DateTime? get lastSyncAt => _lastSyncAt;
  String? get lastError => _lastError;

  int get pendingCount =>
      _syncQueue.where((i) => i.status == SyncStatus.pending).length;

  int get failedCount =>
      _syncQueue.where((i) => i.status == SyncStatus.failed).length;

  // ── Lifecycle ───────────────────────────────────────────────────

  /// Loads local Hive state and reads the stored spreadsheet ID.
  /// Does **not** trigger a sync — [StartupGate] calls [syncNow] only
  /// after auth is confirmed (see `lib/app/startup_gate.dart`). This
  /// avoids a boot-time sync failing with `not_signed_in` when auth
  /// hasn't initialized yet.
    Future<void> bootstrap() async {
    if (_bootstrapped) return;

    _reloadAll();
    _subscribeToBoxes();
    await _initConnectivity();
    _spreadsheetId = await _config.getSpreadsheetId();
    _bootstrapped = true;
    _safeNotify();
  }

    @override
  void dispose() {
    _disposed = true;
    _reloadTimer?.cancel();
    _flushTimer?.cancel();
    _connectivitySub?.cancel();
    _cancelSubscriptions();
    super.dispose();
  }
  // ── Computed · Balances ─────────────────────────────────────────

  /// Per-account computed balance (`saldo_awal + inflows − outflows`).
  Map<String, double> get accountBalances =>
      BalanceCalculator.computeAllBalances(
        accounts: _accounts,
        transactions: _transactions,
      );

  /// Sum of every active account's computed balance.
  double get totalBalance {
    if (_accounts.isEmpty) return 0;
    return accountBalances.values.fold(0.0, (sum, v) => sum + v);
  }

  double balanceOf(String accountId) {
    final balances = accountBalances;
    return balances[accountId] ?? 0;
  }

  /// Active accounts only (non-archived).
  List<AccountRecord> get activeAccounts =>
      _accounts.where((a) => a.isActive).toList(growable: false);

  // ── Computed · Debts / Receivables ──────────────────────────────

  double get totalDebt => _debts
      .where((d) => d.tipe == DebtType.hutang && !d.isPaid)
      .fold(0.0, (sum, d) => sum + d.sisaNominal);

  double get totalReceivables => _debts
      .where((d) => d.tipe == DebtType.piutang && !d.isPaid)
      .fold(0.0, (sum, d) => sum + d.sisaNominal);

  int get activeDebtCount =>
      _debts.where((d) => d.tipe == DebtType.hutang && !d.isPaid).length;

  int get activeReceivableCount =>
      _debts.where((d) => d.tipe == DebtType.piutang && !d.isPaid).length;

  /// The nearest due date among active debts (hutang) — for the Dashboard
  /// "Next due" caption. Null when there are none.
  DateTime? get nextDebtDueDate {
    final dueDates =
        _debts
            .where(
              (d) =>
                  d.tipe == DebtType.hutang &&
                  !d.isPaid &&
                  d.jatuhTempo != null,
            )
            .map((d) => d.jatuhTempo!)
            .toList()
          ..sort();
    return dueDates.isEmpty ? null : dueDates.first;
  }

  // ── Computed · Savings ──────────────────────────────────────────

  /// Savings-flagged accounts joined with metadata + computed balance.
  List<SavingsAccountView> get savingsAccounts {
    final balances = accountBalances;
    final result = <SavingsAccountView>[];
    for (final meta in _savingsMeta) {
      final account = _findAccount(meta.akunId);
      if (account == null) continue;
      if (!account.isActive) continue;
      result.add(
        SavingsAccountView(
          account: account,
          meta: meta,
          balance: balances[account.id] ?? account.saldoAwal,
        ),
      );
    }
    result.sort((a, b) => b.balance.compareTo(a.balance));
    return result;
  }

  double get totalSavings =>
      savingsAccounts.fold(0.0, (sum, v) => sum + v.balance);

  int get savingsAccountCount => savingsAccounts.length;

  int get savingsTargetsSet => savingsAccounts.where((v) => v.hasTarget).length;

  int get savingsTargetsMet =>
      savingsAccounts.where((v) => v.isTargetReached).length;

  // ── Computed · Monthly ──────────────────────────────────────────

  List<TransactionRecord> transactionsInMonth(int year, int month) {
    return _transactions
        .where((t) => t.tanggal.year == year && t.tanggal.month == month)
        .toList(growable: false)
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));
  }

  double monthlySpent(int year, int month) {
    var sum = 0.0;
    for (final tx in _transactions) {
      if (tx.tipe == TxType.pengeluaran &&
          tx.tanggal.year == year &&
          tx.tanggal.month == month) {
        sum += tx.nominal;
      }
    }
    return sum;
  }

  double monthlyIncome(int year, int month) {
    var sum = 0.0;
    for (final tx in _transactions) {
      if (tx.tipe == TxType.pemasukan &&
          tx.tanggal.year == year &&
          tx.tanggal.month == month) {
        sum += tx.nominal;
      }
    }
    return sum;
  }

  double monthlyBudget(int year, int month) {
    final periode = _periodeKey(year, month);
    var sum = 0.0;
    for (final b in _budgets) {
      if (b.periode == periode) sum += b.nominalRencana;
    }
    return sum;
  }

  /// Budgets for a month, paired with their category + actual spend.
  List<BudgetProgress> budgetProgress(int year, int month) {
    final periode = _periodeKey(year, month);
    final result = <BudgetProgress>[];
    for (final budget in _budgets) {
      if (budget.periode != periode) continue;
      final category = _findCategory(budget.kategoriId);
      var spent = 0.0;
      for (final tx in _transactions) {
        if (tx.tipe == TxType.pengeluaran &&
            tx.kategoriId == budget.kategoriId &&
            tx.tanggal.year == year &&
            tx.tanggal.month == month) {
          spent += tx.nominal;
        }
      }
      result.add(
        BudgetProgress(budget: budget, category: category, spent: spent),
      );
    }
    return result;
  }

  /// Newest transactions first, optionally capped.
  List<TransactionRecord> recentTransactions({int limit = 5}) {
    final sorted = [..._transactions]
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return sorted.take(limit).toList(growable: false);
  }

  // ── CRUD · Transactions ─────────────────────────────────────────

  Future<void> saveTransaction(TransactionRecord tx) async {
    await _repo.saveTransaction(tx);
    _reloadTransactions();
    _scheduleFlush();
  }

  Future<void> deleteTransaction(String id) async {
    await _repo.deleteTransaction(id);
    _reloadTransactions();
    _scheduleFlush();
  }

  // ── CRUD · Accounts ─────────────────────────────────────────────

  Future<void> saveAccount(AccountRecord account) async {
    await _repo.saveAccount(account);
    _reloadAccounts();
    _scheduleFlush();
  }

  Future<void> deleteAccount(String id) async {
    await _repo.deleteAccount(id);
    _reloadAccounts();
    _reloadSavingsMeta();
    _reloadTransactions();
    _scheduleFlush();
  }

  // ── CRUD · Categories ───────────────────────────────────────────

  Future<void> saveCategory(CategoryRecord category) async {
    await _repo.saveCategory(category);
    _reloadCategories();
    _scheduleFlush();
  }

  Future<void> deleteCategory(String id) async {
    await _repo.deleteCategory(id);
    _reloadCategories();
    _scheduleFlush();
  }

  // ── CRUD · Debts ────────────────────────────────────────────────

  Future<void> saveDebt(DebtRecord debt) async {
    await _repo.saveDebt(debt);
    _reloadDebts();
    _scheduleFlush();
  }

  Future<void> deleteDebt(String id) async {
    await _repo.deleteDebt(id);
    _reloadDebts();
    _scheduleFlush();
  }

  // ── CRUD · Budgets ──────────────────────────────────────────────

  Future<void> saveBudget(BudgetRecord budget) async {
    await _repo.saveBudget(budget);
    _reloadBudgets();
    _scheduleFlush();
  }

  Future<void> deleteBudget(String id) async {
    await _repo.deleteBudget(id);
    _reloadBudgets();
    _scheduleFlush();
  }

  // ── CRUD · Savings metadata ─────────────────────────────────────

  Future<void> saveSavingsMeta(SavingsMetaRecord meta) async {
    await _repo.saveSavingsMeta(meta);
    _reloadSavingsMeta();
    _scheduleFlush();
  }

  Future<void> deleteSavingsMeta(String id) async {
    await _repo.deleteSavingsMeta(id);
    _reloadSavingsMeta();
    _scheduleFlush();
  }

  // ── Sync actions ────────────────────────────────────────────────

  /// Manual "Sync Now" — flush pending then pull server state.
    Future<void> syncNow() async {
    final id = _spreadsheetId;
    if (id == null || _isSyncing) return;

    _isSyncing = true;
    _lastError = null;
    _safeNotify();

    try {
      // Reset any failed queue items so this manual sync also retries them.
      await _repo.retryFailed();
      await _repo.syncNow(spreadsheetId: id);
      _lastSyncAt = DateTime.now();
    } catch (e) {
      _lastError = e.toString();
    } finally {
      _isSyncing = false;
      _safeNotify();
    }
  }

  /// Reset every failed queue item back to pending so the next flush
  /// retries it. Called by Settings "Retry failed".
  Future<void> retryFailed() async {
    await _repo.retryFailed();
    _reloadSyncQueue();
    _safeNotify();
    _scheduleFlush();
  }

  /// Called by SetupScreen after a successful sign-in + sheet creation.
  Future<void> onConnected(String spreadsheetId) async {
    _spreadsheetId = spreadsheetId;
    _safeNotify();
    await syncNow();
  }

  /// Disconnect flow — clears the stored spreadsheet ID, wipes Hive, and
  /// resets in-memory state. The caller is responsible for signing out
  /// via [AuthService.disconnect] if desired.
  Future<void> disconnect() async {
    // Cancel pending timers BEFORE wiping — a box-watch reload timer
    // scheduled just before this call would otherwise fire mid-wipe and
    // try to read a closed box.
    _reloadTimer?.cancel();
    _flushTimer?.cancel();
    _cancelSubscriptions();

    await _config.clear();
    await _storage.wipeAll();

    _spreadsheetId = null;
    _lastSyncAt = null;
    _lastError = null;

    _reloadAll();
    _subscribeToBoxes();
    _safeNotify();
  }

  // ── Internals ───────────────────────────────────────────────────

  AccountRecord? _findAccount(String id) {
    for (final a in _accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  CategoryRecord? _findCategory(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  String _periodeKey(int year, int month) =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  // ── Reloads ─────────────────────────────────────────────────────

  void _reloadAll() {
    _reloadAccounts();
    _reloadTransactions();
    _reloadCategories();
    _reloadDebts();
    _reloadBudgets();
    _reloadSavingsMeta();
    _reloadSyncQueue();
  }

  void _reloadAccounts() {
    _accounts = _storage.getAllAccounts();
  }

  void _reloadTransactions() {
    _transactions = _storage.getAllTransactions();
  }

  void _reloadCategories() {
    _categories = _storage.getAllCategories();
  }

  void _reloadDebts() {
    _debts = _storage.getAllDebts();
  }

  void _reloadBudgets() {
    _budgets = _storage.getAllBudgets();
  }

  void _reloadSavingsMeta() {
    _savingsMeta = _storage.getAllSavingsMeta();
  }

  void _reloadSyncQueue() {
    _syncQueue = _storage.getAllQueueItems();
  }

  // ── Box subscriptions ───────────────────────────────────────────

  void _subscribeToBoxes() {
    _boxSubs.add(
      _storage.transactionsBox.watch().listen((_) => _scheduleReload()),
    );
    _boxSubs.add(_storage.accountsBox.watch().listen((_) => _scheduleReload()));
    _boxSubs.add(
      _storage.categoriesBox.watch().listen((_) => _scheduleReload()),
    );
    _boxSubs.add(_storage.debtsBox.watch().listen((_) => _scheduleReload()));
    _boxSubs.add(_storage.budgetsBox.watch().listen((_) => _scheduleReload()));
    _boxSubs.add(
      _storage.savingsMetaBox.watch().listen((_) => _scheduleReload()),
    );
    _boxSubs.add(
      _storage.syncQueueBox.watch().listen((_) => _scheduleReload()),
    );
  }

    // ── Connectivity ──────────────────────────────────────────────

  Future<void> _initConnectivity() async {
    try {
      final c = Connectivity();
      final initial = await c.checkConnectivity();
      _isOnline = _onlineFromResult(initial);
      _connectivitySub = c.onConnectivityChanged.listen(_onConnectivityChanged);
    } catch (_) {
      // connectivity_plus unavailable — assume online, skip subscription.
      _isOnline = true;
    }
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final nowOnline = _onlineFromResult(results);
    if (nowOnline && !_isOnline) {
      // Transition offline → online: flush any pending mutations.
      _scheduleFlush();
    }
    _isOnline = nowOnline;
  }

  bool _onlineFromResult(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((r) => r != ConnectivityResult.none);
  }

  void _cancelSubscriptions() {
    for (final sub in _boxSubs) {
      sub.cancel();
    }
    _boxSubs.clear();
  }

  /// Coalesced reload — multiple box events within 16ms collapse to a
  /// single reload + notify. Prevents a flood of rebuilds during
  /// `replaceAll` (which fires one event per put) or `wipeAll`.
  void _scheduleReload() {
    _reloadTimer?.cancel();
    _reloadTimer = Timer(_reloadDebounce, () {
      // Guard against a timer firing after dispose() — boxes may be closed.
      if (_disposed) return;
      _reloadAll();
      _safeNotify();
    });
  }

  // ── Debounced flush ─────────────────────────────────────────────

  void _scheduleFlush() {
    // Reload the queue synchronously so UI reads (pendingCount, failedCount)
    // are correct immediately after a mutation — don't wait for the box-watch
    // debounce timer.
    _reloadSyncQueue();
    _safeNotify();

    if (_spreadsheetId == null) return;
    _flushTimer?.cancel();
    _flushTimer = Timer(_flushDebounce, _runFlush);
  }

  Future<void> _runFlush() async {
    final id = _spreadsheetId;
    if (id == null || _isSyncing) return;

    _isSyncing = true;
    _safeNotify();

    try {
      await _repo.flushQueue(spreadsheetId: id);
      _lastSyncAt = DateTime.now();
    } catch (e) {
      _lastError = e.toString();
    } finally {
      _isSyncing = false;
      _safeNotify();
    }
  }
}
