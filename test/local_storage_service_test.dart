import 'dart:io';

import 'package:finance_tracker/core/models/tx_record.dart';
import 'package:finance_tracker/core/services/local_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('ft_test_');
    Hive.init(tempDir.path);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  setUp(() async {
    await LocalStorageService.instance.init();
  });

  tearDown(() async {
    await LocalStorageService.instance.wipeAll();
  });

  test('put / get / delete transaction round-trip', () async {
    final svc = LocalStorageService.instance;
    final tx = TransactionRecord(
      id: 'tx-1',
      tanggal: DateTime(2026, 12, 26, 10, 30),
      tipe: TxType.pengeluaran,
      kategoriId: 'cat-1',
      akunAsalId: 'acc-1',
      nominal: 50000,
      catatan: 'coffee',
      updatedAt: DateTime(2026, 12, 26, 10, 30),
    );

    await svc.putTransaction(tx);
    expect(svc.getTransaction('tx-1')?.nominal, 50000);
    expect(svc.getAllTransactions().length, 1);

    await svc.deleteTransaction('tx-1');
    expect(svc.getTransaction('tx-1'), isNull);
  });

  test('wipeAll clears every box and keeps the service usable', () async {
    final svc = LocalStorageService.instance;
    await svc.putTransaction(
      TransactionRecord(
        id: 'tx-2',
        tanggal: DateTime.now(),
        tipe: TxType.pemasukan,
        nominal: 100,
        updatedAt: DateTime.now(),
      ),
    );
    expect(svc.getAllTransactions().length, 1);

    await svc.wipeAll();
    expect(svc.getAllTransactions(), isEmpty);

    // Still usable after wipe
    await svc.putTransaction(
      TransactionRecord(
        id: 'tx-3',
        tanggal: DateTime.now(),
        tipe: TxType.pemasukan,
        nominal: 200,
        updatedAt: DateTime.now(),
      ),
    );
    expect(svc.getAllTransactions().length, 1);
  });
}
