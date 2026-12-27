import 'dart:io';

import 'package:finance_tracker/core/models/account_record.dart';
import 'package:finance_tracker/core/models/budget_record.dart';
import 'package:finance_tracker/core/models/savings_meta_record.dart';
import 'package:finance_tracker/core/models/tx_record.dart';
import 'package:finance_tracker/core/providers/finance_provider.dart';
import 'package:finance_tracker/core/services/local_storage_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;
  late FinanceProvider provider;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('ft_provider_test_');
    Hive.init(tempDir.path);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  setUp(() async {
    await LocalStorageService.instance.init();
    provider = FinanceProvider();
    await provider.bootstrap();
  });

  tearDown(() async {
    provider.dispose();
    await LocalStorageService.instance.wipeAll();
  });

  // ── Tests ────────────────────────────────────────────────────────

  test('bootstrap loads empty state and marks bootstrapped', () {
    expect(provider.isBootstrapped, isTrue);
    expect(provider.isConnected, isFalse); // no spreadsheet ID
    expect(provider.accounts, isEmpty);
    expect(provider.transactions, isEmpty);
    expect(provider.totalBalance, 0);
  });

  test('saveAccount writes locally + enqueues + reflects in getters', () async {
    final acc = AccountRecord(
      id: 'acc-1',
      nama: 'BCA',
      tipe: AccountType.bank,
      saldoAwal: 1000000,
    );

    await provider.saveAccount(acc);

    expect(provider.accounts.length, 1);
    expect(provider.accounts.first.nama, 'BCA');
    expect(provider.totalBalance, 1000000);
    expect(provider.pendingCount, 1);
  });

  test(
    'saveTransaction updates account balance via BalanceCalculator',
    () async {
      final acc = AccountRecord(
        id: 'acc-1',
        nama: 'BCA',
        tipe: AccountType.bank,
        saldoAwal: 1000000,
      );
      await provider.saveAccount(acc);

      final tx = TransactionRecord(
        id: 'tx-1',
        tanggal: DateTime(2026, 12, 26, 10),
        tipe: TxType.pengeluaran,
        akunAsalId: 'acc-1',
        nominal: 150000,
        updatedAt: DateTime(2026, 12, 26, 10),
      );
      await provider.saveTransaction(tx);

      expect(provider.totalBalance, 850000);
      expect(provider.balanceOf('acc-1'), 850000);
      expect(provider.monthlySpent(2026, 12), 150000);
    },
  );

  test('budgetProgress pairs budgets with category + actual spend', () async {
    final acc = AccountRecord(
      id: 'acc-1',
      nama: 'BCA',
      tipe: AccountType.bank,
      saldoAwal: 1000000,
    );
    await provider.saveAccount(acc);

    final budget = BudgetRecord(
      id: 'b-1',
      periode: '2026-12',
      kategoriId: 'cat-1',
      nominalRencana: 500000,
      updatedAt: DateTime(2026, 12, 1),
    );
    await provider.saveBudget(budget);

    final tx = TransactionRecord(
      id: 'tx-1',
      tanggal: DateTime(2026, 12, 26),
      tipe: TxType.pengeluaran,
      kategoriId: 'cat-1',
      akunAsalId: 'acc-1',
      nominal: 200000,
      updatedAt: DateTime(2026, 12, 26),
    );
    await provider.saveTransaction(tx);

    final progress = provider.budgetProgress(2026, 12);
    expect(progress.length, 1);
    expect(progress.first.spent, 200000);
    expect(progress.first.ratio, closeTo(0.4, 0.001));
    expect(provider.monthlyBudget(2026, 12), 500000);
  });

  test('savingsAccounts combines account + meta + computed balance', () async {
    final acc = AccountRecord(
      id: 'acc-1',
      nama: 'BCA Tabungan',
      tipe: AccountType.bank,
      saldoAwal: 1000000,
    );
    await provider.saveAccount(acc);

    final meta = SavingsMetaRecord(
      id: 'meta-1',
      akunId: 'acc-1',
      nominalTarget: 2000000,
      warnaHex: '#5B6CFF',
      updatedAt: DateTime(2026, 12, 1),
    );
    await provider.saveSavingsMeta(meta);

    // Add an inflow — savings balance should reflect it.
    final tx = TransactionRecord(
      id: 'tx-1',
      tanggal: DateTime(2026, 12, 26),
      tipe: TxType.pemasukan,
      akunTujuanId: 'acc-1',
      nominal: 500000,
      updatedAt: DateTime(2026, 12, 26),
    );
    await provider.saveTransaction(tx);

    final views = provider.savingsAccounts;
    expect(views.length, 1);
    expect(views.first.balance, 1500000);
    expect(views.first.hasTarget, isTrue);
    expect(views.first.targetProgress, closeTo(0.75, 0.001));
    expect(views.first.isTargetReached, isFalse);
    expect(provider.totalSavings, 1500000);
    expect(provider.savingsTargetsSet, 1);
    expect(provider.savingsTargetsMet, 0);
  });

  test(
    'external Hive write triggers provider reload via box subscription',
    () async {
      expect(provider.accounts, isEmpty);

      // Write directly to Hive (bypassing provider CRUD).
      await LocalStorageService.instance.putAccount(
        AccountRecord(
          id: 'ext-1',
          nama: 'External',
          tipe: AccountType.tunai,
          saldoAwal: 5000,
        ),
      );

      // Wait for the 16ms coalesce timer + notify.
      await Future.delayed(const Duration(milliseconds: 60));

      expect(provider.accounts.length, 1);
      expect(provider.accounts.first.nama, 'External');
    },
  );

  test('disconnect clears state and storage', () async {
    await provider.saveAccount(
      AccountRecord(
        id: 'acc-1',
        nama: 'BCA',
        tipe: AccountType.bank,
        saldoAwal: 1000000,
      ),
    );
    expect(provider.accounts.length, 1);

    await provider.disconnect();

    expect(provider.accounts, isEmpty);
    expect(provider.isConnected, isFalse);
    expect(LocalStorageService.instance.getAllAccounts(), isEmpty);
  });
}
