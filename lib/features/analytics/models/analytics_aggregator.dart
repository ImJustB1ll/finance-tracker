import '../../../app/theme/app_colors.dart';
import '../../../core/models/account_record.dart';
import '../../../core/models/category_record.dart';
import '../../../core/models/tx_record.dart';
import '../../../core/models/budget_record.dart';
import '../../../core/utils/balance_calculator.dart';
import 'analytics_data.dart';

/// Result of aggregating transactions for a period.
///
/// [periodData] feeds Net Flow / Balance Trend / Income vs Expenses.
/// [spendingBreakdown] + [breakdownCaption] feed the Spending Breakdown.
class AnalyticsSnapshot {
  const AnalyticsSnapshot({
    required this.periodData,
    required this.spendingBreakdown,
    required this.breakdownCaption,
  });

  final AnalyticsPeriodData periodData;
  final List<CategorySlice> spendingBreakdown;
  final String breakdownCaption;
}

/// Pure aggregation — no I/O, no widget dependencies.
///
/// Transfer transactions are excluded from income/expense and category
/// breakdown per Section 7.1 of the project doc. Balance trend IS
/// affected by transfers (they move money between accounts —
/// `BalanceCalculator` handles the per-account math).
class AnalyticsAggregator {
  AnalyticsAggregator._();

  /// Computes the full snapshot for [period]. [nowOverride] is for tests —
  /// production always uses the current time.
  static AnalyticsSnapshot compute({
    required AnalyticsPeriod period,
    required List<TransactionRecord> transactions,
    required List<AccountRecord> accounts,
    required List<CategoryRecord> categories,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final buckets = _buildBuckets(period, now);
    final rangeStart = buckets.first.start;
    final rangeEnd = buckets.last.end;

    // Transactions within the current range
    final inRange = transactions
        .where(
          (t) =>
              !t.tanggal.isBefore(rangeStart) && !t.tanggal.isAfter(rangeEnd),
        )
        .toList();

    // Totals
    final income = inRange
        .where((t) => t.tipe == TxType.pemasukan)
        .fold<double>(0, (s, t) => s + t.nominal);
    final expense = inRange
        .where((t) => t.tipe == TxType.pengeluaran)
        .fold<double>(0, (s, t) => s + t.nominal);
    final netFlow = income - expense;

    // Previous equal-length window for delta
    final duration = rangeEnd.difference(rangeStart);
    final previousEnd = rangeStart.subtract(const Duration(seconds: 1));
    final previousStart = previousEnd.subtract(duration);
    final prevInRange = transactions
        .where(
          (t) =>
              !t.tanggal.isBefore(previousStart) &&
              !t.tanggal.isAfter(previousEnd),
        )
        .toList();
    final prevNet =
        prevInRange
            .where((t) => t.tipe == TxType.pemasukan)
            .fold<double>(0, (s, t) => s + t.nominal) -
        prevInRange
            .where((t) => t.tipe == TxType.pengeluaran)
            .fold<double>(0, (s, t) => s + t.nominal);

    final deltaLabel = _deltaLabel(netFlow, prevNet);

    // Balance trend — cumulative balance at end of each bucket
    final trend = <TrendPoint>[];
    for (final b in buckets) {
      final upto = transactions
          .where((t) => !t.tanggal.isAfter(b.end))
          .toList();
      final balances = BalanceCalculator.computeAllBalances(
        accounts: accounts,
        transactions: upto,
      );
      final total = balances.values.fold<double>(0, (s, v) => s + v);
      trend.add(TrendPoint(b.label, total));
    }

    // Income vs expenses per bucket
    final flows = <FlowPoint>[];
    for (final b in buckets) {
      final inBucket = transactions
          .where(
            (t) => !t.tanggal.isBefore(b.start) && !t.tanggal.isAfter(b.end),
          )
          .toList();
      final inc = inBucket
          .where((t) => t.tipe == TxType.pemasukan)
          .fold<double>(0, (s, t) => s + t.nominal);
      final exp = inBucket
          .where((t) => t.tipe == TxType.pengeluaran)
          .fold<double>(0, (s, t) => s + t.nominal);
      flows.add(FlowPoint(b.label, inc, exp));
    }

    return AnalyticsSnapshot(
      periodData: AnalyticsPeriodData(
        netFlow: netFlow,
        deltaLabel: deltaLabel,
        income: income,
        expense: expense,
        trend: trend,
        flows: flows,
      ),
      spendingBreakdown: _spendingBreakdown(inRange, categories),
      breakdownCaption: _breakdownCaption(period),
    );
  }

  // ── Internals ───────────────────────────────────────────────────

  static String _deltaLabel(double current, double previous) {
    if (previous.abs() < 0.01) {
      return current.abs() < 0.01
          ? 'No change vs last period'
          : 'New activity vs last period';
    }
    final delta = (current - previous) / previous.abs() * 100;
    final sign = delta >= 0 ? '+' : '';
    return '$sign${delta.toStringAsFixed(1)}% vs last period';
  }

  static String _breakdownCaption(AnalyticsPeriod period) {
    switch (period) {
      case AnalyticsPeriod.week:
        return '7 days';
      case AnalyticsPeriod.month:
        return '30 days';
      case AnalyticsPeriod.quarter:
        return '3 months';
      case AnalyticsPeriod.year:
        return '1 year';
    }
  }

  static List<CategorySlice> _spendingBreakdown(
    List<TransactionRecord> inRange,
    List<CategoryRecord> categories,
  ) {
    final byCategory = <String, double>{};
    for (final t in inRange) {
      if (t.tipe != TxType.pengeluaran) continue;
      final key = t.kategoriId ?? '__uncategorized__';
      byCategory[key] = (byCategory[key] ?? 0) + t.nominal;
    }

    if (byCategory.isEmpty) return const [];

    final sorted = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    const maxSlices = 6;
    final slices = <CategorySlice>[];

    for (var i = 0; i < sorted.length && i < maxSlices; i++) {
      final entry = sorted[i];
      if (entry.key == '__uncategorized__') {
        slices.add(
          CategorySlice(
            name: 'Uncategorized',
            amount: entry.value,
            color: AppColors.catGray,
          ),
        );
      } else {
        final cat = _findCategory(categories, entry.key);
        if (cat != null) {
          slices.add(
            CategorySlice(
              name: cat.nama,
              amount: entry.value,
              color: cat.color,
            ),
          );
        }
      }
    }

    if (sorted.length > maxSlices) {
      final otherSum = sorted
          .skip(maxSlices)
          .fold<double>(0, (s, e) => s + e.value);
      slices.add(
        CategorySlice(
          name: 'Other',
          amount: otherSum,
          color: AppColors.catGray,
        ),
      );
    }

    return slices;
  }

  static List<BudgetRecord> filterCopyableBudgets({
    required List<BudgetRecord> previousBudgets,
    required Set<String> targetBudgetedCategoryIds,
    required Set<String> activeCategoryIds,
  }) {
    return previousBudgets
        .where((b) => !targetBudgetedCategoryIds.contains(b.kategoriId))
        .where((b) => activeCategoryIds.contains(b.kategoriId))
        .toList(growable: false);
  }

  static CategoryRecord? _findCategory(
    List<CategoryRecord> categories,
    String id,
  ) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  static List<_Bucket> _buildBuckets(AnalyticsPeriod period, DateTime now) {
    switch (period) {
      case AnalyticsPeriod.week:
        return _dailyBuckets(now, 7);
      case AnalyticsPeriod.month:
        return _weeklyBuckets(now, 5);
      case AnalyticsPeriod.quarter:
        return _monthlyBuckets(now, 3, useFullMonthNames: true);
      case AnalyticsPeriod.year:
        return _monthlyBuckets(now, 12, useFullMonthNames: false);
    }
  }

  static List<_Bucket> _dailyBuckets(DateTime now, int count) {
    final today = DateTime(now.year, now.month, now.day);
    const labels = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final buckets = <_Bucket>[];
    for (var i = count - 1; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final end = i == 0
          ? now
          : day.add(const Duration(hours: 23, minutes: 59, seconds: 59));
      buckets.add(_Bucket(start: day, end: end, label: labels[day.weekday]));
    }
    return buckets;
  }

  static List<_Bucket> _weeklyBuckets(DateTime now, int count) {
    final today = DateTime(now.year, now.month, now.day);
    final buckets = <_Bucket>[];
    for (var i = count - 1; i >= 0; i--) {
      final endDay = today.subtract(Duration(days: i * 7));
      final startDay = endDay.subtract(const Duration(days: 6));
      final start = DateTime(startDay.year, startDay.month, startDay.day);
      final end = i == 0
          ? now
          : DateTime(endDay.year, endDay.month, endDay.day, 23, 59, 59);
      buckets.add(_Bucket(start: start, end: end, label: 'W${count - i}'));
    }
    return buckets;
  }

  static List<_Bucket> _monthlyBuckets(
    DateTime now,
    int count, {
    required bool useFullMonthNames,
  }) {
    const fullLabels = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const shortLabels = [
      'J',
      'F',
      'M',
      'A',
      'M',
      'J',
      'J',
      'A',
      'S',
      'O',
      'N',
      'D',
    ];
    final labels = useFullMonthNames ? fullLabels : shortLabels;

    final buckets = <_Bucket>[];
    for (var i = count - 1; i >= 0; i--) {
      final monthStart = DateTime(now.year, now.month - i, 1);
      final nextMonth = DateTime(monthStart.year, monthStart.month + 1, 1);
      final end = i == 0 ? now : nextMonth.subtract(const Duration(seconds: 1));
      buckets.add(
        _Bucket(
          start: monthStart,
          end: end,
          label: labels[monthStart.month - 1],
        ),
      );
    }
    return buckets;
  }
}

class _Bucket {
  const _Bucket({required this.start, required this.end, required this.label});

  final DateTime start;
  final DateTime end;
  final String label;
}
