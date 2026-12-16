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
      netFlow: 420,
      deltaPercent: 2.1,
      income: 1500,
      expense: 1080,
      trend: [
        TrendPoint('M', 23800),
        TrendPoint('T', 24050),
        TrendPoint('W', 24310),
        TrendPoint('T', 24180),
        TrendPoint('F', 24520),
        TrendPoint('S', 24670),
        TrendPoint('S', 24850),
      ],
      flows: [
        FlowPoint('M', 320, 180),
        FlowPoint('T', 240, 140),
        FlowPoint('W', 180, 260),
        FlowPoint('T', 260, 190),
        FlowPoint('F', 340, 150),
        FlowPoint('S', 100, 90),
        FlowPoint('S', 60, 70),
      ],
    ),
    AnalyticsPeriod.month: AnalyticsPeriodData(
      netFlow: 880,
      deltaPercent: 3.4,
      income: 5000,
      expense: 4120,
      trend: [
        TrendPoint('W1', 21000),
        TrendPoint('W2', 22050),
        TrendPoint('W3', 22400),
        TrendPoint('W4', 23200),
        TrendPoint('W5', 24100),
        TrendPoint('W6', 24850),
      ],
      flows: [
        FlowPoint('W1', 1200, 980),
        FlowPoint('W2', 900, 1100),
        FlowPoint('W3', 1100, 860),
        FlowPoint('W4', 1050, 720),
        FlowPoint('W5', 750, 460),
      ],
    ),
    AnalyticsPeriod.quarter: AnalyticsPeriodData(
      netFlow: 2640,
      deltaPercent: 8.2,
      income: 15000,
      expense: 12360,
      trend: [
        TrendPoint('W1', 18000),
        TrendPoint('W2', 19200),
        TrendPoint('W3', 20100),
        TrendPoint('W4', 21400),
        TrendPoint('W5', 22600),
        TrendPoint('W6', 24850),
      ],
      flows: [
        FlowPoint('Apr', 4800, 4100),
        FlowPoint('May', 5100, 4300),
        FlowPoint('Jun', 5100, 3960),
      ],
    ),
    AnalyticsPeriod.year: AnalyticsPeriodData(
      netFlow: 9200,
      deltaPercent: 18.5,
      income: 62000,
      expense: 52800,
      trend: [
        TrendPoint('J', 15200),
        TrendPoint('F', 15800),
        TrendPoint('M', 16400),
        TrendPoint('A', 17100),
        TrendPoint('M', 17900),
        TrendPoint('J', 18600),
        TrendPoint('J', 19400),
        TrendPoint('A', 20100),
        TrendPoint('S', 21000),
        TrendPoint('O', 22000),
        TrendPoint('N', 23100),
        TrendPoint('D', 24850),
      ],
      flows: [
        FlowPoint('Jan', 9000, 8200),
        FlowPoint('Mar', 10200, 8800),
        FlowPoint('May', 10400, 9100),
        FlowPoint('Jul', 10600, 8600),
        FlowPoint('Sep', 10800, 9000),
        FlowPoint('Nov', 11000, 9100),
      ],
    ),
  };

  static AnalyticsPeriodData forPeriod(AnalyticsPeriod period) =>
      _byPeriod[period]!;

  /// Fixed "this month" spending breakdown (independent of the
  /// period selector — the card carries a caption saying so).
  static const List<CategorySlice> thisMonthBreakdown = [
    CategorySlice(name: 'Housing', amount: 2400, color: AppColors.catIndigo),
    CategorySlice(name: 'Groceries', amount: 620, color: AppColors.catTeal),
    CategorySlice(name: 'Dining', amount: 480, color: AppColors.catAmber),
    CategorySlice(name: 'Transport', amount: 310, color: AppColors.catPurple),
    CategorySlice(name: 'Shopping', amount: 210, color: AppColors.catPink),
    CategorySlice(name: 'Other', amount: 100, color: AppColors.catGray),
  ];
}
