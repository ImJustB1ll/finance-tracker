import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/domain_values.dart';
import '../constants/sheet_constants.dart';
import 'parsing_helpers.dart';

part 'category_record.g.dart';

/// `Master_Kategori.tipe` — wire values in [CategoryTypes].
@HiveType(typeId: 12)
enum CategoryType {
  @HiveField(0)
  pemasukan,
  @HiveField(1)
  pengeluaran;

  String get wireValue {
    switch (this) {
      case CategoryType.pemasukan:
        return CategoryTypes.pemasukan;
      case CategoryType.pengeluaran:
        return CategoryTypes.pengeluaran;
    }
  }

  static CategoryType fromWire(String? value) {
    switch (value) {
      case CategoryTypes.pemasukan:
        return CategoryType.pemasukan;
      case CategoryTypes.pengeluaran:
        return CategoryType.pengeluaran;
      default:
        return CategoryType.pengeluaran;
    }
  }
}

@HiveType(typeId: 2)
class CategoryRecord extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String nama;

  @HiveField(2)
  final CategoryType tipe;

  @HiveField(3)
  final String ikon; // Code.gs default: "category"

  @HiveField(4)
  final String warnaHex; // Code.gs default: "#607D8B"

  @HiveField(5)
  final bool isActive;

  CategoryRecord({
    required this.id,
    required this.nama,
    required this.tipe,
    this.ikon = 'category',
    this.warnaHex = '#607D8B',
    this.isActive = true,
  });

  factory CategoryRecord.fromJson(Map<String, dynamic> json) {
    return CategoryRecord(
      id: parseString(json[CategoryFields.id]),
      nama: parseString(json[CategoryFields.nama]),
      tipe: CategoryType.fromWire(json[CategoryFields.tipe]?.toString()),
      ikon: parseString(json[CategoryFields.ikon]).isEmpty
          ? 'category'
          : parseString(json[CategoryFields.ikon]),
      warnaHex: parseString(json[CategoryFields.warnaHex]).isEmpty
          ? '#607D8B'
          : parseString(json[CategoryFields.warnaHex]),
      isActive: parseBool(json[CategoryFields.isActive], fallback: true),
    );
  }

  Map<String, dynamic> toJson() => {
    CategoryFields.id: id,
    CategoryFields.nama: nama,
    CategoryFields.tipe: tipe.wireValue,
    CategoryFields.ikon: ikon,
    CategoryFields.warnaHex: warnaHex,
    CategoryFields.isActive: isActive,
  };

  /// Parses [warnaHex] into a [Color]. Returns grey on invalid input.
  Color get color {
    final hex = warnaHex.replaceFirst('#', '');
    if (hex.length != 6 && hex.length != 8) return const Color(0xFF607D8B);
    final value = int.tryParse(hex, radix: 16);
    if (value == null) return const Color(0xFF607D8B);
    if (hex.length == 6) return Color(0xFF000000 | value);
    return Color(value);
  }

  CategoryRecord copyWith({
    String? id,
    String? nama,
    CategoryType? tipe,
    String? ikon,
    String? warnaHex,
    bool? isActive,
  }) {
    return CategoryRecord(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      tipe: tipe ?? this.tipe,
      ikon: ikon ?? this.ikon,
      warnaHex: warnaHex ?? this.warnaHex,
      isActive: isActive ?? this.isActive,
    );
  }
}

extension CategoryTypeX on CategoryType {
  String get label {
    switch (this) {
      case CategoryType.pemasukan:
        return 'Income';
      case CategoryType.pengeluaran:
        return 'Expense';
    }
  }
}
