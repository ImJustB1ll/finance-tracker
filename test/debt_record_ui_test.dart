import 'package:finance_tracker/core/models/debt_record.dart';
import 'package:finance_tracker/features/debts/models/debt_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('id_ID', null);
    await initializeDateFormatting('en_US', null);
  });

  group('DebtRecordUI.dueLabel', () {
    DebtRecord debt({DateTime? dueDate}) => DebtRecord(
      id: 'd1',
      tipe: DebtType.hutang,
      pihak: 'Andi',
      nominalAwal: 1000,
      sisaNominal: 500,
      tanggalMulai: DateTime(2026, 1, 1),
      jatuhTempo: dueDate,
      status: DebtStatus.belumLunas,
      updatedAt: DateTime(2026, 1, 1),
    );

    DateTime dateOnly(int daysFromNow) {
      final now = DateTime.now();
      final d = DateTime(
        now.year,
        now.month,
        now.day,
      ).add(Duration(days: daysFromNow));
      return d;
    }

    test('singular — Due in 1 day (not "1 days")', () {
      final d = debt(dueDate: dateOnly(1));
      expect(d.dueLabel, contains('Due in 1 day '));
      expect(d.dueLabel, isNot(contains('1 days')));
    });

    test('plural — Due in 2 days', () {
      final d = debt(dueDate: dateOnly(2));
      expect(d.dueLabel, contains('Due in 2 days'));
    });

    test('Due today when due date is today', () {
      final d = debt(dueDate: dateOnly(0));
      expect(d.dueLabel, 'Due today');
    });

    test('Overdue for past due date', () {
      final d = debt(dueDate: dateOnly(-2));
      expect(d.dueLabel, startsWith('Overdue'));
    });

    test('Paid when debt is Lunas', () {
      final paidDebt = DebtRecord(
        id: 'd2',
        tipe: DebtType.hutang,
        pihak: 'Andi',
        nominalAwal: 1000,
        sisaNominal: 0,
        tanggalMulai: DateTime(2026, 1, 1),
        jatuhTempo: dateOnly(-5),
        status: DebtStatus.lunas,
        updatedAt: DateTime(2026, 1, 1),
      );
      expect(paidDebt.dueLabel, 'Paid');
    });

    test('No due date when jatuhTempo is null', () {
      final d = debt(dueDate: null);
      expect(d.dueLabel, 'No due date');
    });
  });
}
