import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../constants/sheet_constants.dart';
import 'parsing_helpers.dart';

part 'budget_record.g.dart';

@HiveType(typeId: 4)
class BudgetRecord extends HiveObject {
  @HiveField(0)
  final String id;

  /// Format: `yyyy-MM` (e.g. `2026-12`).
  @HiveField(1)
  final String periode;

  @HiveField(2)
  final String kategoriId;

  @HiveField(3)
  final double nominalRencana;

  @HiveField(4)
  final String catatan;

  @HiveField(5)
  final DateTime updatedAt;

  BudgetRecord({
    required this.id,
    required this.periode,
    required this.kategoriId,
    required this.nominalRencana,
    this.catatan = '',
    required this.updatedAt,
  });

  factory BudgetRecord.fromJson(Map<String, dynamic> json) {
    return BudgetRecord(
      id: parseString(json[BudgetFields.id]),
      periode: parseString(json[BudgetFields.periode]),
      kategoriId: parseString(json[BudgetFields.kategoriId]),
      nominalRencana: parseDouble(json[BudgetFields.nominalRencana]),
      catatan: parseString(json[BudgetFields.catatan]),
      updatedAt: parseDate(json[BudgetFields.updatedAt]),
    );
  }

  Map<String, dynamic> toJson() => {
    BudgetFields.id: id,
    BudgetFields.periode: periode,
    BudgetFields.kategoriId: kategoriId,
    BudgetFields.nominalRencana: nominalRencana,
    BudgetFields.catatan: catatan,
    BudgetFields.updatedAt: updatedAt.toIso8601String(),
  };

  BudgetRecord copyWith({
    String? id,
    String? periode,
    String? kategoriId,
    double? nominalRencana,
    String? catatan,
    DateTime? updatedAt,
  }) {
    return BudgetRecord(
      id: id ?? this.id,
      periode: periode ?? this.periode,
      kategoriId: kategoriId ?? this.kategoriId,
      nominalRencana: nominalRencana ?? this.nominalRencana,
      catatan: catatan ?? this.catatan,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
