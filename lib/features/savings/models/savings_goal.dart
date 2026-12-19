import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';

class SavingsContribution {
  const SavingsContribution({
    required this.id,
    required this.amount,
    required this.date,
    this.note = '',
  });

  final String id;
  final double amount;
  final DateTime date;
  final String note;
}

class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.color,
    this.targetDate,
    this.note = '',
    required this.updatedAt,
    this.contributions = const [],
  });

  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final Color color;
  final DateTime? targetDate;
  final String note;
  final DateTime updatedAt;
  final List<SavingsContribution> contributions;

  bool get isCompleted => currentAmount >= targetAmount;

  double get remainingAmount =>
      (targetAmount - currentAmount).clamp(0.0, targetAmount);

  double get progress {
    if (targetAmount <= 0) return 0;
    return (currentAmount / targetAmount).clamp(0.0, 1.0);
  }

  bool get isOverdueTarget {
    if (isCompleted || targetDate == null) return false;
    final today = DateTime.now();
    final target = DateTime(
      targetDate!.year,
      targetDate!.month,
      targetDate!.day,
    );
    final current = DateTime(today.year, today.month, today.day);
    return target.isBefore(current);
  }

  String get statusLabel {
    if (isCompleted) return 'Completed';
    if (targetDate == null) return 'No deadline';
    final today = DateTime.now();
    final target = DateTime(
      targetDate!.year,
      targetDate!.month,
      targetDate!.day,
    );
    final current = DateTime(today.year, today.month, today.day);
    final diff = target.difference(current).inDays;

    if (diff < 0) return 'Overdue • ${Dates.short(targetDate!)}';
    if (diff == 0) return 'Target today';
    return 'Target ${Dates.short(targetDate!)}';
  }

  SavingsGoal copyWith({
    String? id,
    String? name,
    double? targetAmount,
    double? currentAmount,
    Color? color,
    DateTime? targetDate,
    bool clearTargetDate = false,
    String? note,
    DateTime? updatedAt,
    List<SavingsContribution>? contributions,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      color: color ?? this.color,
      targetDate:
          clearTargetDate ? null : (targetDate ?? this.targetDate),
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
      contributions: contributions ?? this.contributions,
    );
  }
}

class SavingsMockData {
  SavingsMockData._();

  static const Color _coral = Color(0xFFE8506E);
  static const Color _amber = Color(0xFFFFB84D);
  static const Color _sunset = Color(0xFFFF8A5B);
  static const Color _rose = Color(0xFFF2545B);

  /// Baseline matches Dashboard SavingsDistribution:
  /// total saved Rp 8.500.000, 2 of 4 goals completed.
  static List<SavingsGoal> initial() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return [
      SavingsGoal(
        id: 's-1',
        name: 'Emergency Fund',
        targetAmount: 4200000,
        currentAmount: 4200000,
        color: _coral,
        targetDate: today.subtract(const Duration(days: 10)),
        note: 'Completed emergency cushion',
        updatedAt: today.subtract(const Duration(days: 10)),
        contributions: [
          SavingsContribution(
            id: 'sc-1',
            amount: 4200000,
            date: today.subtract(const Duration(days: 10)),
            note: 'Final contribution',
          ),
        ],
      ),
      SavingsGoal(
        id: 's-2',
        name: 'Investments',
        targetAmount: 2400000,
        currentAmount: 2400000,
        color: _amber,
        targetDate: today.subtract(const Duration(days: 20)),
        note: 'Index fund starter',
        updatedAt: today.subtract(const Duration(days: 20)),
        contributions: [
          SavingsContribution(
            id: 'sc-2',
            amount: 2400000,
            date: today.subtract(const Duration(days: 20)),
            note: 'Completed target',
          ),
        ],
      ),
      SavingsGoal(
        id: 's-3',
        name: 'Travel',
        targetAmount: 3000000,
        currentAmount: 1200000,
        color: _sunset,
        targetDate: today.add(const Duration(days: 60)),
        note: 'Year-end trip',
        updatedAt: today.subtract(const Duration(days: 5)),
        contributions: [
          SavingsContribution(
            id: 'sc-3',
            amount: 600000,
            date: today.subtract(const Duration(days: 5)),
            note: 'Monthly savings',
          ),
          SavingsContribution(
            id: 'sc-4',
            amount: 600000,
            date: today.subtract(const Duration(days: 20)),
            note: 'Starting balance',
          ),
        ],
      ),
      SavingsGoal(
        id: 's-4',
        name: 'New Car',
        targetAmount: 5000000,
        currentAmount: 700000,
        color: _rose,
        targetDate: today.add(const Duration(days: 180)),
        note: 'Down payment fund',
        updatedAt: today.subtract(const Duration(days: 10)),
        contributions: [
          SavingsContribution(
            id: 'sc-5',
            amount: 700000,
            date: today.subtract(const Duration(days: 10)),
            note: 'Starting balance',
          ),
        ],
      ),
    ];
  }
}