/// Structural constants that mirror the Google Apps Script contract.
///
/// - [SheetTabs]      — exact tab names at the bottom of the user's spreadsheet
/// - [ApiActions]     — `action` values for GET (?action=) and POST (JSON body)
/// - [*Fields]        — column headers (Row 1) per tab, exact match required
/// - [FetchAllKeys]   — JSON keys in the `fetch_all` response
///
/// Any change here requires a matching change in the user's spreadsheet,
/// `apps_script/Code.gs`, and/or the sheet's existing data.
library;

/// Google Sheets tab names. Must match the exact tab names in the
/// spreadsheet — case, underscores, no trailing spaces.
class SheetTabs {
  SheetTabs._();

  static const String transaksi = 'Transaksi';
  static const String masterAkun = 'Master_Akun';
  static const String masterKategori = 'Master_Kategori';
  static const String hutangPiutang = 'Hutang_Piutang';
  static const String anggaran = 'Anggaran';
  static const String rekeningTabungan = 'Rekening_Tabungan';

  /// All tabs the app expects to exist.
  /// Used by SetupScreen to validate the connection on first run.
  static const List<String> all = [
    transaksi,
    masterAkun,
    masterKategori,
    hutangPiutang,
    anggaran,
    rekeningTabungan,
  ];
}

/// Apps Script action names.
///
/// GET (`?action=<name>`): [fetchAll] only.
/// POST (`{ "action": "<name>", "data": { ... } }`): everything else.
class ApiActions {
  ApiActions._();

  // ── GET ─────────────────────────────────────────────────────
  static const String fetchAll = 'fetch_all';

  // ── POST · Transactions ─────────────────────────────────────
  static const String createTx = 'create_tx';
  static const String updateTx = 'update_tx';
  static const String upsertTx = 'upsert_tx';
  static const String deleteTx = 'delete_tx';

  // ── POST · Accounts ─────────────────────────────────────────
  static const String upsertAkun = 'upsert_akun';
  static const String deleteAkun = 'delete_akun';

  // ── POST · Categories ───────────────────────────────────────
  static const String upsertKategori = 'upsert_kategori';
  static const String deleteKategori = 'delete_kategori';

  // ── POST · Debts / Receivables ──────────────────────────────
  static const String upsertHutang = 'upsert_hutang';
  static const String deleteHutang = 'delete_hutang';

  // ── POST · Budgets ──────────────────────────────────────────
  static const String upsertAnggaran = 'upsert_anggaran';
  static const String deleteAnggaran = 'delete_anggaran';

  // ── POST · Savings metadata ─────────────────────────────────
  static const String upsertSavingsMeta = 'upsert_savings_meta';
  static const String deleteSavingsMeta = 'delete_savings_meta';
}

// ── Column headers per tab (Row 1, exact) ──────────────────────

/// `Transaksi` — Columns A–J.
class TxFields {
  TxFields._();

  static const String id = 'id';
  static const String tanggal = 'tanggal';
  static const String tipe = 'tipe';
  static const String kategoriId = 'kategori_id'; // optional for Transfer
  static const String akunAsalId = 'akun_asal_id'; // Pengeluaran + Transfer
  static const String akunTujuanId = 'akun_tujuan_id'; // Pemasukan + Transfer
  static const String nominal = 'nominal';
  static const String catatan = 'catatan';
  static const String updatedAt = 'updated_at';
  static const String hutangId = 'hutang_id'; // optional link to Hutang_Piutang

  /// Column order A→J — used to build headers and to map raw rows.
  static const List<String> headerOrder = [
    id,
    tanggal,
    tipe,
    kategoriId,
    akunAsalId,
    akunTujuanId,
    nominal,
    catatan,
    updatedAt,
    hutangId,
  ];
}

/// `Master_Akun` — Columns A–F.
class AccountFields {
  AccountFields._();

  static const String id = 'id';
  static const String nama = 'nama';
  static const String tipe = 'tipe';
  static const String saldoAwal = 'saldo_awal';
  static const String ikon = 'ikon'; // Code.gs default: "wallet"
  static const String isActive = 'is_active';

  // AccountFields — append
  static const List<String> headerOrder = [
    id,
    nama,
    tipe,
    saldoAwal,
    ikon,
    isActive,
  ];
}

/// `Master_Kategori` — Columns A–F.
class CategoryFields {
  CategoryFields._();

  static const String id = 'id';
  static const String nama = 'nama';
  static const String tipe = 'tipe';
  static const String ikon = 'ikon'; // Code.gs default: "category"
  static const String warnaHex = 'warna_hex'; // Code.gs default: "#607D8B"
  static const String isActive = 'is_active';

  // CategoryFields — append
  static const List<String> headerOrder = [
    id,
    nama,
    tipe,
    ikon,
    warnaHex,
    isActive,
  ];
}

/// `Hutang_Piutang` — Columns A–J.
class DebtFields {
  DebtFields._();

  static const String id = 'id';
  static const String tipe = 'tipe';
  static const String pihak = 'pihak';
  static const String nominalAwal = 'nominal_awal';
  static const String sisaNominal = 'sisa_nominal';
  static const String tanggalMulai = 'tanggal_mulai'; // YYYY-MM-DD
  static const String jatuhTempo = 'jatuh_tempo'; // YYYY-MM-DD, optional
  static const String status = 'status';
  static const String catatan = 'catatan';
  static const String updatedAt = 'updated_at';

  // DebtFields — append
  static const List<String> headerOrder = [
    id,
    tipe,
    pihak,
    nominalAwal,
    sisaNominal,
    tanggalMulai,
    jatuhTempo,
    status,
    catatan,
    updatedAt,
  ];
}

/// `Anggaran` — Columns A–F.
class BudgetFields {
  BudgetFields._();

  static const String id = 'id';
  static const String periode = 'periode'; // YYYY-MM
  static const String kategoriId = 'kategori_id';
  static const String nominalRencana = 'nominal_rencana';
  static const String catatan = 'catatan';
  static const String updatedAt = 'updated_at';

  // BudgetFields — append
  static const List<String> headerOrder = [
    id,
    periode,
    kategoriId,
    nominalRencana,
    catatan,
    updatedAt,
  ];
}

/// `Rekening_Tabungan` — Columns A–F.
///
/// Row presence means the linked account is a savings account.
/// Balance is NOT stored here — derive from `Master_Akun` + `Transaksi`.
class SavingsMetaFields {
  SavingsMetaFields._();

  static const String id = 'id';
  static const String akunId = 'akun_id';
  static const String nominalTarget = 'nominal_target'; // blank = no target
  static const String warnaHex = 'warna_hex';
  static const String catatan = 'catatan';
  static const String updatedAt = 'updated_at';

  // SavingsMetaFields — append
  static const List<String> headerOrder = [
    id,
    akunId,
    nominalTarget,
    warnaHex,
    catatan,
    updatedAt,
  ];
}

/// Top-level JSON keys in the `fetch_all` response.
class FetchAllKeys {
  FetchAllKeys._();

  static const String status = 'status';
  static const String message = 'message';
  static const String data = 'data';

  /// Keys under `data`.
  static const String transaksi = 'transaksi';
  static const String akun = 'akun';
  static const String kategori = 'kategori';
  static const String hutang = 'hutang';
  static const String anggaran = 'anggaran';
  static const String tabunganMeta = 'tabungan_meta';
}

/// Entity type tags carried on each [SyncQueueItem]. Used by the
/// repository to route a queue item to the right Hive box when
/// re-applying pending changes on top of a server refresh.
class SyncEntityTypes {
  SyncEntityTypes._();

  static const String tx = 'tx';
  static const String akun = 'akun';
  static const String kategori = 'kategori';
  static const String hutang = 'hutang';
  static const String anggaran = 'anggaran';
  static const String savingsMeta = 'savings_meta';
}
