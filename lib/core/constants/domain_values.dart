/// Wire-format Indonesian strings for enum-like fields.
///
/// These are the exact values stored in Google Sheets and returned by Apps
/// Script. They are the single source of truth for Dart-enum ↔ sheet-string
/// serialization. Do NOT translate or rename without migrating the sheet's
/// existing data.
library;

/// `Transaksi.tipe`
class TxTypes {
  TxTypes._();
  static const String pemasukan = 'Pemasukan';
  static const String pengeluaran = 'Pengeluaran';
  static const String transfer = 'Transfer';

  static const List<String> all = [pemasukan, pengeluaran, transfer];
}

/// `Master_Akun.tipe`
class AccountTypes {
  AccountTypes._();
  static const String tunai = 'Tunai';
  static const String bank = 'Bank';
  static const String eWallet = 'E-Wallet';

  static const List<String> all = [tunai, bank, eWallet];
}

/// `Master_Kategori.tipe`
class CategoryTypes {
  CategoryTypes._();
  static const String pemasukan = 'Pemasukan';
  static const String pengeluaran = 'Pengeluaran';

  static const List<String> all = [pemasukan, pengeluaran];
}

/// `Hutang_Piutang.tipe`
class DebtTypes {
  DebtTypes._();
  static const String hutang = 'Hutang';
  static const String piutang = 'Piutang';

  static const List<String> all = [hutang, piutang];
}

/// `Hutang_Piutang.status`
class DebtStatuses {
  DebtStatuses._();
  static const String belumLunas = 'Belum Lunas';
  static const String lunas = 'Lunas';

  static const List<String> all = [belumLunas, lunas];
}
