import '../../../app/formatters.dart';
import '../../../core/models/debt_record.dart';

/// UI-only helpers derived from [DebtRecord] fields.
///
/// Kept out of `core/models/debt_record.dart` so the core model stays
/// pure data (parsing + serialization). Dashboard-facing labels and
/// derived booleans live here so the Debts UI can use them without
/// re-implementing.
extension DebtRecordUI on DebtRecord {
  bool get isOverdue {
    if (isPaid || jatuhTempo == null) return false;
    final today = DateTime.now();
    final due = DateTime(jatuhTempo!.year, jatuhTempo!.month, jatuhTempo!.day);
    final current = DateTime(today.year, today.month, today.day);
    return due.isBefore(current);
  }

  bool get isDueSoon {
    if (isPaid || jatuhTempo == null || isOverdue) return false;
    final today = DateTime.now();
    final due = DateTime(jatuhTempo!.year, jatuhTempo!.month, jatuhTempo!.day);
    final current = DateTime(today.year, today.month, today.day);
    final diff = due.difference(current).inDays;
    return diff >= 0 && diff <= 3;
  }

  double get paidAmount => (nominalAwal - sisaNominal).clamp(0.0, nominalAwal);

  double get progress {
    if (nominalAwal <= 0) return 0;
    return (paidAmount / nominalAwal).clamp(0.0, 1.0);
  }

  bool get isPartiallyPaid => !isPaid && paidAmount > 0;

  String get typeLabel => tipe == DebtType.hutang ? 'Debt' : 'Receivable';

  String get dueLabel {
    if (isPaid) return 'Paid';
    if (jatuhTempo == null) return 'No due date';
    final today = DateTime.now();
    final due = DateTime(jatuhTempo!.year, jatuhTempo!.month, jatuhTempo!.day);
    final current = DateTime(today.year, today.month, today.day);
    final diff = due.difference(current).inDays;

    if (diff < 0) return 'Overdue • ${Dates.short(jatuhTempo!)}';
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due in 1 day • ${Dates.short(jatuhTempo!)}';
    return 'Due in $diff days • ${Dates.short(jatuhTempo!)}';
  }
}
