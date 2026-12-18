import '../../../app/formatters.dart';

enum DebtType { hutang, piutang }

enum DebtStatus { belumLunas, lunas }

class DebtItem {
  const DebtItem({
    required this.id,
    required this.type,
    required this.partyName,
    required this.initialAmount,
    required this.remainingAmount,
    required this.startDate,
    this.dueDate,
    required this.status,
    this.note = '',
    required this.updatedAt,
  });

  final String id;
  final DebtType type;
  final String partyName;
  final double initialAmount;
  final double remainingAmount;
  final DateTime startDate;
  final DateTime? dueDate;
  final DebtStatus status;
  final String note;
  final DateTime updatedAt;

  bool get isPaid => status == DebtStatus.lunas || remainingAmount <= 0;

  bool get isOverdue {
    if (isPaid || dueDate == null) return false;
    final today = DateTime.now();
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    final current = DateTime(today.year, today.month, today.day);
    return due.isBefore(current);
  }

  bool get isDueSoon {
    if (isPaid || dueDate == null || isOverdue) return false;
    final today = DateTime.now();
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    final current = DateTime(today.year, today.month, today.day);
    final diff = due.difference(current).inDays;
    return diff >= 0 && diff <= 3;
  }

  double get paidAmount =>
      (initialAmount - remainingAmount).clamp(0.0, initialAmount);

  double get progress {
    if (initialAmount <= 0) return 0;
    return (paidAmount / initialAmount).clamp(0.0, 1.0);
  }

  bool get isPartiallyPaid => !isPaid && paidAmount > 0;

  String get typeLabel => type == DebtType.hutang ? 'Debt' : 'Receivable';

  String get dueLabel {
    if (isPaid) return 'Paid';
    if (dueDate == null) return 'No due date';
    final today = DateTime.now();
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    final current = DateTime(today.year, today.month, today.day);
    final diff = due.difference(current).inDays;

    if (diff < 0) return 'Overdue • ${Dates.short(dueDate!)}';
    if (diff == 0) return 'Due today';
    return 'Due in $diff days • ${Dates.short(dueDate!)}';
  }

  DebtItem copyWith({
    String? id,
    DebtType? type,
    String? partyName,
    double? initialAmount,
    double? remainingAmount,
    DateTime? startDate,
    DateTime? dueDate,
    bool clearDueDate = false,
    DebtStatus? status,
    String? note,
    DateTime? updatedAt,
  }) {
    final nextRemaining = remainingAmount ?? this.remainingAmount;
    return DebtItem(
      id: id ?? this.id,
      type: type ?? this.type,
      partyName: partyName ?? this.partyName,
      initialAmount: initialAmount ?? this.initialAmount,
      remainingAmount: nextRemaining < 0 ? 0 : nextRemaining,
      startDate: startDate ?? this.startDate,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      status: status ??
          (nextRemaining <= 0 ? DebtStatus.lunas : DebtStatus.belumLunas),
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class DebtMockData {
  DebtMockData._();

  /// Matches Dashboard baseline:
  /// active debt Rp 1.200.000 (1), active receivable Rp 350.000 (1),
  /// next debt due in 3 days.
  static List<DebtItem> initial() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      DebtItem(
        id: 'd-1',
        type: DebtType.hutang,
        partyName: 'Andi Pratama',
        initialAmount: 2000000,
        remainingAmount: 1200000,
        startDate: today.subtract(const Duration(days: 30)),
        dueDate: today.add(const Duration(days: 3)),
        status: DebtStatus.belumLunas,
        note: 'Installment 2 of 3',
        updatedAt: now,
      ),
      DebtItem(
        id: 'd-2',
        type: DebtType.piutang,
        partyName: 'Siti Rahma',
        initialAmount: 500000,
        remainingAmount: 350000,
        startDate: today.subtract(const Duration(days: 14)),
        dueDate: today.add(const Duration(days: 10)),
        status: DebtStatus.belumLunas,
        note: 'Shared trip expenses',
        updatedAt: now,
      ),
      DebtItem(
        id: 'd-3',
        type: DebtType.hutang,
        partyName: 'Rina Kusuma',
        initialAmount: 400000,
        remainingAmount: 0,
        startDate: today.subtract(const Duration(days: 40)),
        dueDate: today.subtract(const Duration(days: 14)),
        status: DebtStatus.lunas,
        note: 'Lunch split',
        updatedAt: today.subtract(const Duration(days: 14)),
      ),
      DebtItem(
        id: 'd-4',
        type: DebtType.piutang,
        partyName: 'Dimas Saputra',
        initialAmount: 200000,
        remainingAmount: 0,
        startDate: today.subtract(const Duration(days: 25)),
        dueDate: today.subtract(const Duration(days: 5)),
        status: DebtStatus.lunas,
        note: 'Concert ticket',
        updatedAt: today.subtract(const Duration(days: 5)),
      ),
    ];
  }
}