import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../constants/domain_values.dart';
import '../constants/sheet_constants.dart';
import 'parsing_helpers.dart';

part 'debt_record.g.dart';

/// `Hutang_Piutang.tipe` — wire values in [DebtTypes].
@HiveType(typeId: 13)
enum DebtType {
  @HiveField(0)
  hutang,
  @HiveField(1)
  piutang;

  String get wireValue {
    switch (this) {
      case DebtType.hutang:
        return DebtTypes.hutang;
      case DebtType.piutang:
        return DebtTypes.piutang;
    }
  }

  static DebtType fromWire(String? value) {
    switch (value) {
      case DebtTypes.hutang:
        return DebtType.hutang;
      case DebtTypes.piutang:
        return DebtType.piutang;
      default:
        return DebtType.hutang;
    }
  }
}

/// `Hutang_Piutang.status` — wire values in [DebtStatuses].
@HiveType(typeId: 14)
enum DebtStatus {
  @HiveField(0)
  belumLunas,
  @HiveField(1)
  lunas;

  String get wireValue {
    switch (this) {
      case DebtStatus.belumLunas:
        return DebtStatuses.belumLunas;
      case DebtStatus.lunas:
        return DebtStatuses.lunas;
    }
  }

  static DebtStatus fromWire(String? value) {
    switch (value) {
      case DebtStatuses.belumLunas:
        return DebtStatus.belumLunas;
      case DebtStatuses.lunas:
        return DebtStatus.lunas;
      default:
        return DebtStatus.belumLunas;
    }
  }
}

@HiveType(typeId: 3)
class DebtRecord extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DebtType tipe;

  @HiveField(2)
  final String pihak;

  @HiveField(3)
  final double nominalAwal;

  @HiveField(4)
  final double sisaNominal;

  @HiveField(5)
  final DateTime tanggalMulai;

  @HiveField(6)
  final DateTime? jatuhTempo;

  @HiveField(7)
  final DebtStatus status;

  @HiveField(8)
  final String catatan;

  @HiveField(9)
  final DateTime updatedAt;

  DebtRecord({
    required this.id,
    required this.tipe,
    required this.pihak,
    required this.nominalAwal,
    required this.sisaNominal,
    required this.tanggalMulai,
    this.jatuhTempo,
    required this.status,
    this.catatan = '',
    required this.updatedAt,
  });

  factory DebtRecord.fromJson(Map<String, dynamic> json) {
    final sisa = parseDouble(json[DebtFields.sisaNominal]);
    final rawStatus = json[DebtFields.status]?.toString();
    // Auto-derive Lunas when sisa <= 0 even if the sheet still says Belum Lunas.
    final derivedStatus = sisa <= 0 && rawStatus != null && rawStatus.isNotEmpty
        ? DebtStatus.lunas
        : DebtStatus.fromWire(rawStatus);

    return DebtRecord(
      id: parseString(json[DebtFields.id]),
      tipe: DebtType.fromWire(json[DebtFields.tipe]?.toString()),
      pihak: parseString(json[DebtFields.pihak]),
      nominalAwal: parseDouble(json[DebtFields.nominalAwal]),
      sisaNominal: sisa,
      tanggalMulai: parseDate(json[DebtFields.tanggalMulai]),
      jatuhTempo: parseDateOnly(json[DebtFields.jatuhTempo]),
      status: derivedStatus,
      catatan: parseString(json[DebtFields.catatan]),
      updatedAt: parseDate(json[DebtFields.updatedAt]),
    );
  }

  Map<String, dynamic> toJson() => {
    DebtFields.id: id,
    DebtFields.tipe: tipe.wireValue,
    DebtFields.pihak: pihak,
    DebtFields.nominalAwal: nominalAwal,
    DebtFields.sisaNominal: sisaNominal,
    DebtFields.tanggalMulai: formatDateOnly(tanggalMulai),
    DebtFields.jatuhTempo: jatuhTempo == null
        ? ''
        : formatDateOnly(jatuhTempo!),
    DebtFields.status: status.wireValue,
    DebtFields.catatan: catatan,
    DebtFields.updatedAt: updatedAt.toIso8601String(),
  };

  bool get isPaid => status == DebtStatus.lunas || sisaNominal <= 0;

  DebtRecord copyWith({
    String? id,
    DebtType? tipe,
    String? pihak,
    double? nominalAwal,
    double? sisaNominal,
    DateTime? tanggalMulai,
    DateTime? jatuhTempo,
    bool clearJatuhTempo = false,
    DebtStatus? status,
    String? catatan,
    DateTime? updatedAt,
  }) {
    final nextSisa = sisaNominal ?? this.sisaNominal;
    return DebtRecord(
      id: id ?? this.id,
      tipe: tipe ?? this.tipe,
      pihak: pihak ?? this.pihak,
      nominalAwal: nominalAwal ?? this.nominalAwal,
      sisaNominal: nextSisa < 0 ? 0 : nextSisa,
      tanggalMulai: tanggalMulai ?? this.tanggalMulai,
      jatuhTempo: clearJatuhTempo ? null : (jatuhTempo ?? this.jatuhTempo),
      status:
          status ?? (nextSisa <= 0 ? DebtStatus.lunas : DebtStatus.belumLunas),
      catatan: catatan ?? this.catatan,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
