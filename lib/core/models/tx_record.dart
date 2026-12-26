import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../constants/domain_values.dart';
import '../constants/sheet_constants.dart';
import 'parsing_helpers.dart';

part 'tx_record.g.dart';

/// `Transaksi.tipe` — wire values in [TxTypes].
@HiveType(typeId: 10)
enum TxType {
  @HiveField(0)
  pemasukan,
  @HiveField(1)
  pengeluaran,
  @HiveField(2)
  transfer;

  String get wireValue {
    switch (this) {
      case TxType.pemasukan:
        return TxTypes.pemasukan;
      case TxType.pengeluaran:
        return TxTypes.pengeluaran;
      case TxType.transfer:
        return TxTypes.transfer;
    }
  }

  /// Safe fallback = pengeluaran (won't inflate income totals on bad data).
  static TxType fromWire(String? value) {
    switch (value) {
      case TxTypes.pemasukan:
        return TxType.pemasukan;
      case TxTypes.pengeluaran:
        return TxType.pengeluaran;
      case TxTypes.transfer:
        return TxType.transfer;
      default:
        return TxType.pengeluaran;
    }
  }
}

@HiveType(typeId: 0)
class TransactionRecord extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime tanggal;

  @HiveField(2)
  final TxType tipe;

  @HiveField(3)
  final String? kategoriId; // optional (null for Transfer)

  @HiveField(4)
  final String? akunAsalId; // Pengeluaran + Transfer

  @HiveField(5)
  final String? akunTujuanId; // Pemasukan + Transfer

  @HiveField(6)
  final double nominal;

  @HiveField(7)
  final String catatan;

  @HiveField(8)
  final DateTime updatedAt;

  @HiveField(9)
  final String? hutangId; // optional link to Hutang_Piutang

  TransactionRecord({
    required this.id,
    required this.tanggal,
    required this.tipe,
    this.kategoriId,
    this.akunAsalId,
    this.akunTujuanId,
    required this.nominal,
    this.catatan = '',
    required this.updatedAt,
    this.hutangId,
  });

  factory TransactionRecord.fromJson(Map<String, dynamic> json) {
    return TransactionRecord(
      id: parseString(json[TxFields.id]),
      tanggal: parseDate(json[TxFields.tanggal]),
      tipe: TxType.fromWire(json[TxFields.tipe]?.toString()),
      kategoriId: parseNullableString(json[TxFields.kategoriId]),
      akunAsalId: parseNullableString(json[TxFields.akunAsalId]),
      akunTujuanId: parseNullableString(json[TxFields.akunTujuanId]),
      nominal: parseDouble(json[TxFields.nominal]),
      catatan: parseString(json[TxFields.catatan]),
      updatedAt: parseDate(json[TxFields.updatedAt]),
      hutangId: parseNullableString(json[TxFields.hutangId]),
    );
  }

  Map<String, dynamic> toJson() => {
    TxFields.id: id,
    TxFields.tanggal: formatDate(tanggal),
    TxFields.tipe: tipe.wireValue,
    TxFields.kategoriId: kategoriId ?? '',
    TxFields.akunAsalId: akunAsalId ?? '',
    TxFields.akunTujuanId: akunTujuanId ?? '',
    TxFields.nominal: nominal,
    TxFields.catatan: catatan,
    TxFields.updatedAt: updatedAt.toIso8601String(),
    TxFields.hutangId: hutangId ?? '',
  };

  TransactionRecord copyWith({
    String? id,
    DateTime? tanggal,
    TxType? tipe,
    String? kategoriId,
    bool clearKategoriId = false,
    String? akunAsalId,
    bool clearAkunAsalId = false,
    String? akunTujuanId,
    bool clearAkunTujuanId = false,
    double? nominal,
    String? catatan,
    DateTime? updatedAt,
    String? hutangId,
    bool clearHutangId = false,
  }) {
    return TransactionRecord(
      id: id ?? this.id,
      tanggal: tanggal ?? this.tanggal,
      tipe: tipe ?? this.tipe,
      kategoriId: clearKategoriId ? null : (kategoriId ?? this.kategoriId),
      akunAsalId: clearAkunAsalId ? null : (akunAsalId ?? this.akunAsalId),
      akunTujuanId: clearAkunTujuanId
          ? null
          : (akunTujuanId ?? this.akunTujuanId),
      nominal: nominal ?? this.nominal,
      catatan: catatan ?? this.catatan,
      updatedAt: updatedAt ?? this.updatedAt,
      hutangId: clearHutangId ? null : (hutangId ?? this.hutangId),
    );
  }
}
