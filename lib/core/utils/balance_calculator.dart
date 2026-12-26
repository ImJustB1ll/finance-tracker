import '../models/account_record.dart';
import '../models/tx_record.dart';

/// Pure balance math per Section 7.1 of the project doc:
///
///   balance(account) = saldo_awal + sum(inflows) − sum(outflows)
///
/// - `Pemasukan` adds to `akun_tujuan_id`
/// - `Pengeluaran` subtracts from `akun_asal_id`
/// - `Transfer` subtracts from `akun_asal_id` AND adds to `akun_tujuan_id`
///
/// Never reads Hive or the network — callers pass in-memory lists.
class BalanceCalculator {
  BalanceCalculator._();

  /// Balance for one account.
  static double computeAccountBalance({
    required AccountRecord account,
    required List<TransactionRecord> transactions,
  }) {
    var balance = account.saldoAwal;
    for (final tx in transactions) {
      switch (tx.tipe) {
        case TxType.pemasukan:
          if (tx.akunTujuanId == account.id) balance += tx.nominal;
          break;
        case TxType.pengeluaran:
          if (tx.akunAsalId == account.id) balance -= tx.nominal;
          break;
        case TxType.transfer:
          if (tx.akunAsalId == account.id) balance -= tx.nominal;
          if (tx.akunTujuanId == account.id) balance += tx.nominal;
          break;
      }
    }
    return balance;
  }

  /// Balances for every account at once. Returns `{ accountId → balance }`.
  /// More efficient than calling [computeAccountBalance] per account when
  /// you need them all (Dashboard, Savings).
  static Map<String, double> computeAllBalances({
    required List<AccountRecord> accounts,
    required List<TransactionRecord> transactions,
  }) {
    final balances = <String, double>{
      for (final a in accounts) a.id: a.saldoAwal,
    };

    for (final tx in transactions) {
      switch (tx.tipe) {
        case TxType.pemasukan:
          final t = tx.akunTujuanId;
          if (t != null && balances.containsKey(t)) {
            balances[t] = balances[t]! + tx.nominal;
          }
          break;
        case TxType.pengeluaran:
          final a = tx.akunAsalId;
          if (a != null && balances.containsKey(a)) {
            balances[a] = balances[a]! - tx.nominal;
          }
          break;
        case TxType.transfer:
          final a = tx.akunAsalId;
          final t = tx.akunTujuanId;
          if (a != null && balances.containsKey(a)) {
            balances[a] = balances[a]! - tx.nominal;
          }
          if (t != null && balances.containsKey(t)) {
            balances[t] = balances[t]! + tx.nominal;
          }
          break;
      }
    }
    return balances;
  }
}
