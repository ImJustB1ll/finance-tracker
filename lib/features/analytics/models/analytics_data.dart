import 'package:material_ui/material_ui.dart';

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
    required this.deltaLabel,
    required this.income,
    required this.expense,
    required this.trend,
    required this.flows,
  });

  final double netFlow;

  /// Pre-formatted delta string, e.g. `+3.4% vs last period`,
  /// `No change vs last period`, or `New activity vs last period`.
  final String deltaLabel;

  final double income;
  final double expense;
  final List<TrendPoint> trend;
  final List<FlowPoint> flows;
}
