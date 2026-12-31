import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'package:material_ui/material_ui.dart';
import '../constants/sheet_constants.dart';
import 'parsing_helpers.dart';

part 'savings_meta_record.g.dart';

/// Metadata for a savings account. Row presence in `Rekening_Tabungan`
/// means the linked `Master_Akun` account is a savings account — there is
/// no `is_savings` column.
///
/// **Balance is NOT stored here.** Derive it from the linked account's
/// `saldo_awal + inflows − outflows` per Section 7.1 of the project doc.
@HiveType(typeId: 5)
class SavingsMetaRecord extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String akunId;

  /// Optional target. Null = no target set.
  @HiveField(2)
  final double? nominalTarget;

  @HiveField(3)
  final String warnaHex;

  @HiveField(4)
  final String catatan;

  @HiveField(5)
  final DateTime updatedAt;

  SavingsMetaRecord({
    required this.id,
    required this.akunId,
    this.nominalTarget,
    this.warnaHex = '#5B6CFF',
    this.catatan = '',
    required this.updatedAt,
  });

  factory SavingsMetaRecord.fromJson(Map<String, dynamic> json) {
    return SavingsMetaRecord(
      id: parseString(json[SavingsMetaFields.id]),
      akunId: parseString(json[SavingsMetaFields.akunId]),
      nominalTarget: parseNullableDouble(json[SavingsMetaFields.nominalTarget]),
      warnaHex: parseString(json[SavingsMetaFields.warnaHex]).isEmpty
          ? '#5B6CFF'
          : parseString(json[SavingsMetaFields.warnaHex]),
      catatan: parseString(json[SavingsMetaFields.catatan]),
      updatedAt: parseDate(json[SavingsMetaFields.updatedAt]),
    );
  }

  Map<String, dynamic> toJson() => {
    SavingsMetaFields.id: id,
    SavingsMetaFields.akunId: akunId,
    SavingsMetaFields.nominalTarget: nominalTarget ?? '',
    SavingsMetaFields.warnaHex: warnaHex,
    SavingsMetaFields.catatan: catatan,
    SavingsMetaFields.updatedAt: updatedAt.toIso8601String(),
  };

  bool get hasTarget => nominalTarget != null && nominalTarget! > 0;

  /// Parses [warnaHex] into a [Color]. Returns `#5B6CFF` (catIndigo) on
  /// invalid input.
  Color get color {
    final hex = warnaHex.replaceFirst('#', '');
    if (hex.length != 6 && hex.length != 8) return const Color(0xFF5B6CFF);
    final value = int.tryParse(hex, radix: 16);
    if (value == null) return const Color(0xFF5B6CFF);
    if (hex.length == 6) return Color(0xFF000000 | value);
    return Color(value);
  }

  SavingsMetaRecord copyWith({
    String? id,
    String? akunId,
    double? nominalTarget,
    bool clearNominalTarget = false,
    String? warnaHex,
    String? catatan,
    DateTime? updatedAt,
  }) {
    return SavingsMetaRecord(
      id: id ?? this.id,
      akunId: akunId ?? this.akunId,
      nominalTarget: clearNominalTarget
          ? null
          : (nominalTarget ?? this.nominalTarget),
      warnaHex: warnaHex ?? this.warnaHex,
      catatan: catatan ?? this.catatan,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
