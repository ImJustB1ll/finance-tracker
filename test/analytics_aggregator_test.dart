import 'package:finance_tracker/core/models/budget_record.dart';
import 'package:finance_tracker/core/models/account_record.dart';
import 'package:finance_tracker/core/models/category_record.dart';
import 'package:finance_tracker/core/models/tx_record.dart';
import 'package:finance_tracker/features/analytics/models/analytics_aggregator.dart';
import 'package:finance_tracker/features/analytics/models/analytics_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AnalyticsAggregator', () {
    test('empty transactions → zeros + empty breakdown', () {
      final snapshot = AnalyticsAggregator.compute(
        period: AnalyticsPeriod.week,
        transactions: [],
        accounts: [],
        categories: [],
        nowOverride: DateTime(2026, 12, 27, 12),
      );

      expect(snapshot.periodData.netFlow, 0);
      expect(snapshot.periodData.income, 0);
      expect(snapshot.periodData.expense, 0);
      expect(snapshot.spendingBreakdown, isEmpty);
      expect(snapshot.periodData.trend.length, 7);
      expect(snapshot.periodData.flows.length, 7);
      expect(snapshot.periodData.deltaLabel, contains('No change'));
    });

    test('single income → net flow equals income, "New activity" delta', () {
      final now = DateTime(2026, 12, 27, 12);
      final tx = TransactionRecord(
        id: 'tx-1',
        tanggal: DateTime(2026, 12, 26, 10),
        tipe: TxType.pemasukan,
        nominal: 500000,
        updatedAt: now,
      );

      final snapshot = AnalyticsAggregator.compute(
        period: AnalyticsPeriod.week,
        transactions: [tx],
        accounts: [],
        categories: [],
        nowOverride: now,
      );

      expect(snapshot.periodData.netFlow, 500000);
      expect(snapshot.periodData.income, 500000);
      expect(snapshot.periodData.expense, 0);
      expect(snapshot.periodData.deltaLabel, contains('New activity'));
    });

    test('transfer excluded from income/expense totals', () {
      final now = DateTime(2026, 12, 27, 12);
      final txs = [
        TransactionRecord(
          id: 'tx-1',
          tanggal: DateTime(2026, 12, 26, 10),
          tipe: TxType.pemasukan,
          nominal: 1000,
          updatedAt: now,
        ),
        TransactionRecord(
          id: 'tx-2',
          tanggal: DateTime(2026, 12, 26, 11),
          tipe: TxType.transfer,
          nominal: 500,
          updatedAt: now,
        ),
        TransactionRecord(
          id: 'tx-3',
          tanggal: DateTime(2026, 12, 26, 12),
          tipe: TxType.pengeluaran,
          nominal: 200,
          updatedAt: now,
        ),
      ];

      final snapshot = AnalyticsAggregator.compute(
        period: AnalyticsPeriod.week,
        transactions: txs,
        accounts: [],
        categories: [],
        nowOverride: now,
      );

      expect(snapshot.periodData.income, 1000);
      expect(snapshot.periodData.expense, 200);
      expect(snapshot.periodData.netFlow, 800);
    });

    test('delta compares to previous equal-length window', () {
      final now = DateTime(2026, 12, 27, 12);
      final txs = [
        // Current 7-day window: net = -100
        TransactionRecord(
          id: 'tx-1',
          tanggal: DateTime(2026, 12, 26, 10),
          tipe: TxType.pengeluaran,
          nominal: 100,
          updatedAt: now,
        ),
        // Previous 7-day window: net = -50
        TransactionRecord(
          id: 'tx-2',
          tanggal: DateTime(2026, 12, 20, 10),
          tipe: TxType.pengeluaran,
          nominal: 50,
          updatedAt: now,
        ),
      ];

      final snapshot = AnalyticsAggregator.compute(
        period: AnalyticsPeriod.week,
        transactions: txs,
        accounts: [],
        categories: [],
        nowOverride: now,
      );

      expect(snapshot.periodData.netFlow, -100);
      // delta = (-100 - -50) / 50 × 100 = -100%
      expect(snapshot.periodData.deltaLabel, contains('-100.0%'));
    });

    test('spending breakdown sorted desc, capped at 6 + Other', () {
      final now = DateTime(2026, 12, 27, 12);
      final categories = [
        for (var i = 0; i < 8; i++)
          CategoryRecord(
            id: 'cat-$i',
            nama: 'Cat $i',
            tipe: CategoryType.pengeluaran,
            warnaHex: '#5B6CFF',
          ),
      ];
      final txs = [
        for (var i = 0; i < 8; i++)
          TransactionRecord(
            id: 'tx-$i',
            tanggal: DateTime(2026, 12, 26, 10),
            tipe: TxType.pengeluaran,
            kategoriId: 'cat-$i',
            nominal: 100000 * (i + 1), // 100k, 200k, …, 800k
            updatedAt: now,
          ),
      ];

      final snapshot = AnalyticsAggregator.compute(
        period: AnalyticsPeriod.week,
        transactions: txs,
        accounts: [],
        categories: categories,
        nowOverride: now,
      );

      // Top 6 categories (800k down to 300k) + Other (200k + 100k = 300k)
      expect(snapshot.spendingBreakdown.length, 7);
      expect(snapshot.spendingBreakdown.first.name, 'Cat 7');
      expect(snapshot.spendingBreakdown.first.amount, 800000);
      expect(snapshot.spendingBreakdown.last.name, 'Other');
      expect(snapshot.spendingBreakdown.last.amount, 300000);
    });

    test('balance trend reflects cumulative balance at each bucket end', () {
      final now = DateTime(2026, 12, 27, 12);
      final accounts = [
        AccountRecord(
          id: 'acc-1',
          nama: 'BCA',
          tipe: AccountType.bank,
          saldoAwal: 1000000,
        ),
      ];
      final txs = [
        TransactionRecord(
          id: 'tx-1',
          tanggal: DateTime(2026, 12, 25, 10),
          tipe: TxType.pengeluaran,
          akunAsalId: 'acc-1',
          nominal: 200000,
          updatedAt: now,
        ),
        TransactionRecord(
          id: 'tx-2',
          tanggal: DateTime(2026, 12, 27, 9),
          tipe: TxType.pemasukan,
          akunTujuanId: 'acc-1',
          nominal: 500000,
          updatedAt: now,
        ),
      ];

      final snapshot = AnalyticsAggregator.compute(
        period: AnalyticsPeriod.week,
        transactions: txs,
        accounts: accounts,
        categories: [],
        nowOverride: now,
      );

      // Last trend point = current balance = 1M − 200k + 500k = 1.3M
      expect(snapshot.periodData.trend.last.value, 1300000);
    });

    test('breakdown caption reflects the period', () {
      for (final entry in {
        AnalyticsPeriod.week: '7 days',
        AnalyticsPeriod.month: '30 days',
        AnalyticsPeriod.quarter: '3 months',
        AnalyticsPeriod.year: '1 year',
      }.entries) {
        final snapshot = AnalyticsAggregator.compute(
          period: entry.key,
          transactions: [],
          accounts: [],
          categories: [],
          nowOverride: DateTime(2026, 12, 27, 12),
        );
        expect(snapshot.breakdownCaption, entry.value);
      }
    });
  });
      group('filterCopyableBudgets', () {
    BudgetRecord budget(String id, String kategoriId, double amount) =>
        BudgetRecord(
          id: id,
          periode: '2026-11',
          kategoriId: kategoriId,
          nominalRencana: amount,
          updatedAt: DateTime(2026, 11, 1),
        );

    test('excludes categories already budgeted in target month', () {
      final result = AnalyticsAggregator.filterCopyableBudgets(
        previousBudgets: [
          budget('b1', 'cat-1', 500000),
          budget('b2', 'cat-2', 300000),
        ],
        targetBudgetedCategoryIds: {'cat-1'},
        activeCategoryIds: {'cat-1', 'cat-2'},
      );

      expect(result.length, 1);
      expect(result.first.kategoriId, 'cat-2');
    });

    test('excludes archived categories', () {
      final result = AnalyticsAggregator.filterCopyableBudgets(
        previousBudgets: [
          budget('b1', 'cat-1', 500000),
          budget('b2', 'cat-2', 300000),
        ],
        targetBudgetedCategoryIds: {},
        activeCategoryIds: {'cat-1'}, // cat-2 archived
      );

      expect(result.length, 1);
      expect(result.first.kategoriId, 'cat-1');
    });

    test('empty previous budgets → empty result', () {
      final result = AnalyticsAggregator.filterCopyableBudgets(
        previousBudgets: [],
        targetBudgetedCategoryIds: {},
        activeCategoryIds: {'cat-1'},
      );

      expect(result, isEmpty);
    });

    test('all categories already budgeted → empty result', () {
      final result = AnalyticsAggregator.filterCopyableBudgets(
        previousBudgets: [
          budget('b1', 'cat-1', 500000),
          budget('b2', 'cat-2', 300000),
        ],
        targetBudgetedCategoryIds: {'cat-1', 'cat-2'},
        activeCategoryIds: {'cat-1', 'cat-2'},
      );

      expect(result, isEmpty);
    });
  });
}
