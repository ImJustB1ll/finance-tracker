import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

enum AnalyticsPeriod { week, month, quarter, year }

extension AnalyticsPeriodX on AnalyticsPeriod {
  String get label {
    switch (this) {
      case AnalyticsPeriod.week:
        return '7D';
      case AnalyticsPeriod.month:
        return '30D';
      case AnalyticsPeriod.quarter:
        return '3M';
      case AnalyticsPeriod.year:
        return '1Y';
    }
  }
}

class TrendPoint {
  const TrendPoint(this.label, this.value);
  final String label;
  final double value;
}

class FlowPoint {
  const FlowPoint(this.label, this.income, this.expense);
  final String label;
  final double income;
  final double expense;
}

class CategorySlice {
  const CategorySlice({
    required this.name,
    required this.amount,
    required this.color,
  });

  final String name;
  final double amount;
  final Color color;
}

class AnalyticsPeriodData {
  const AnalyticsPeriodData({
    required this.netFlow,
    required this.deltaPercent,
    required this.income,
    required this.expense,
    required this.trend,
    required this.flows,
  });

  final double netFlow;
  final double deltaPercent;
  final double income;
  final double expense;
  final List<TrendPoint> trend;
  final List<FlowPoint> flows;
}

class AnalyticsData {
  AnalyticsData._();

  static const Map<AnalyticsPeriod, AnalyticsPeriodData> _byPeriod = {
    AnalyticsPeriod.week: AnalyticsPeriodData(
      netFlow: 420000,
      deltaPercent: 2.1,
      income: 1500000,
      expense: 1080000,
      trend: [
        TrendPoint('M', 23800000),
        TrendPoint('T', 24050000),
        TrendPoint('W', 24310000),
        TrendPoint('T', 24180000),
        TrendPoint('F', 24520000),
        TrendPoint('S', 24670000),
        TrendPoint('S', 24850000),
      ],
      flows: [
        FlowPoint('M', 320000, 180000),
        FlowPoint('T', 240000, 140000),
        FlowPoint('W', 180000, 260000),
        FlowPoint('T', 260000, 190000),
        FlowPoint('F', 340000, 150000),
        FlowPoint('S', 100000, 90000),
        FlowPoint('S', 60000, 70000),
      ],
    ),
    AnalyticsPeriod.month: AnalyticsPeriodData(
      netFlow: 880000,
      deltaPercent: 3.4,
      income: 5000000,
      expense: 4120000,
      trend: [
        TrendPoint('W1', 21000000),
        TrendPoint('W2', 22050000),
        TrendPoint('W3', 22400000),
        TrendPoint('W4', 23200000),
        TrendPoint('W5', 24100000),
        TrendPoint('W6', 24850000),
      ],
      flows: [
        FlowPoint('W1', 1200000, 980000),
        FlowPoint('W2', 900000, 1100000),
        FlowPoint('W3', 1100000, 860000),
        FlowPoint('W4', 1050000, 720000),
        FlowPoint('W5', 750000, 460000),
      ],
    ),
    AnalyticsPeriod.quarter: AnalyticsPeriodData(
      netFlow: 2640000,
      deltaPercent: 8.2,
      income: 15000000,
      expense: 12360000,
      trend: [
        TrendPoint('W1', 18000000),
        TrendPoint('W2', 19200000),
        TrendPoint('W3', 20100000),
        TrendPoint('W4', 21400000),
        TrendPoint('W5', 22600000),
        TrendPoint('W6', 24850000),
      ],
      flows: [
        FlowPoint('Apr', 4800000, 4100000),
        FlowPoint('May', 5100000, 4300000),
        FlowPoint('Jun', 5100000, 3960000),
      ],
    ),
    AnalyticsPeriod.year: AnalyticsPeriodData(
      netFlow: 9200000,
      deltaPercent: 18.5,
      income: 62000000,
      expense: 52800000,
      trend: [
        TrendPoint('J', 15200000),
        TrendPoint('F', 15800000),
        TrendPoint('M', 16400000),
        TrendPoint('A', 17100000),
        TrendPoint('M', 17900000),
        TrendPoint('J', 18600000),
        TrendPoint('J', 19400000),
        TrendPoint('A', 20100000),
        TrendPoint('S', 21000000),
        TrendPoint('O', 22000000),
        TrendPoint('N', 23100000),
        TrendPoint('D', 24850000),
      ],
      flows: [
        FlowPoint('Jan', 9000000, 8200000),
        FlowPoint('Mar', 10200000, 8800000),
        FlowPoint('May', 10400000, 9100000),
        FlowPoint('Jul', 10600000, 8600000),
        FlowPoint('Sep', 10800000, 9000000),
        FlowPoint('Nov', 11000000, 9100000),
      ],
    ),
  };

  static AnalyticsPeriodData forPeriod(AnalyticsPeriod period) =>
      _byPeriod[period]!;

  /// Fixed "this month" breakdown — totals 4,120,000 to match budget spent.
  static const List<CategorySlice> thisMonthBreakdown = [
    CategorySlice(name: 'Housing', amount: 2400000, color: AppColors.catIndigo),
    CategorySlice(name: 'Groceries', amount: 620000, color: AppColors.catTeal),
    CategorySlice(name: 'Dining', amount: 480000, color: AppColors.catAmber),
    CategorySlice(
      name: 'Transport',
      amount: 310000,
      color: AppColors.catPurple,
    ),
    CategorySlice(name: 'Shopping', amount: 210000, color: AppColors.catPink),
    CategorySlice(name: 'Other', amount: 100000, color: AppColors.catGray),
  ];
}
