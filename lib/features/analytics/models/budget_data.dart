class BudgetPlanItem {
  const BudgetPlanItem({
    required this.categoryName,
    required this.planned,
    required this.spent,
  });

  final String categoryName;
  final double planned;
  final double spent;
}

class BudgetData {
  BudgetData._();

  static List<BudgetPlanItem> forMonth(DateTime month) {
    final now = DateTime.now();
    final current = DateTime(now.year, now.month);
    final previous = DateTime(now.year, now.month - 1);
    final target = DateTime(month.year, month.month);

    final isCurrent =
        target.year == current.year && target.month == current.month;
    final isPrevious =
        target.year == previous.year && target.month == previous.month;

    if (isCurrent) return _current;
    if (isPrevious) return _previous;
    return const [];
  }

  /// Planned total 5,000,000; spent total 4,120,000.
  static const List<BudgetPlanItem> _current = [
    BudgetPlanItem(categoryName: 'Housing', planned: 2500000, spent: 2400000),
    BudgetPlanItem(categoryName: 'Groceries', planned: 700000, spent: 620000),
    BudgetPlanItem(categoryName: 'Dining', planned: 480000, spent: 480000),
    BudgetPlanItem(categoryName: 'Transport', planned: 400000, spent: 310000),
    BudgetPlanItem(categoryName: 'Shopping', planned: 300000, spent: 210000),
    BudgetPlanItem(categoryName: 'Other', planned: 620000, spent: 100000),
  ];

  /// Previous month plan — slightly different so "Copy last month" is visible.
  static const List<BudgetPlanItem> _previous = [
    BudgetPlanItem(categoryName: 'Housing', planned: 2400000, spent: 2300000),
    BudgetPlanItem(categoryName: 'Groceries', planned: 650000, spent: 590000),
    BudgetPlanItem(categoryName: 'Dining', planned: 500000, spent: 470000),
    BudgetPlanItem(categoryName: 'Transport', planned: 450000, spent: 360000),
    BudgetPlanItem(categoryName: 'Shopping', planned: 350000, spent: 280000),
    BudgetPlanItem(categoryName: 'Other', planned: 650000, spent: 150000),
  ];
}
