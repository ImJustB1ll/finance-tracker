import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../constants/domain_values.dart';
import '../constants/sheet_constants.dart';
import 'parsing_helpers.dart';

part 'account_record.g.dart';

/// `Master_Akun.tipe` — wire values in [AccountTypes].
@HiveType(typeId: 11)
enum AccountType {
  @HiveField(0)
  tunai,
  @HiveField(1)
  bank,
  @HiveField(2)
  eWallet;

  String get wireValue {
    switch (this) {
      case AccountType.tunai:
        return AccountTypes.tunai;
      case AccountType.bank:
        return AccountTypes.bank;
      case AccountType.eWallet:
        return AccountTypes.eWallet;
    }
  }

  static AccountType fromWire(String? value) {
    switch (value) {
      case AccountTypes.tunai:
        return AccountType.tunai;
      case AccountTypes.bank:
        return AccountType.bank;
      case AccountTypes.eWallet:
        return AccountType.eWallet;
      default:
        return AccountType.bank;
    }
  }
}

@HiveType(typeId: 1)
class AccountRecord extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String nama;

  @HiveField(2)
  final AccountType tipe;

  @HiveField(3)
  final double saldoAwal;

  @HiveField(4)
  final String ikon; // Code.gs default: "wallet"

  @HiveField(5)
  final bool isActive;

  AccountRecord({
    required this.id,
    required this.nama,
    required this.tipe,
    required this.saldoAwal,
    this.ikon = 'wallet',
    this.isActive = true,
  });

  factory AccountRecord.fromJson(Map<String, dynamic> json) {
    return AccountRecord(
      id: parseString(json[AccountFields.id]),
      nama: parseString(json[AccountFields.nama]),
      tipe: AccountType.fromWire(json[AccountFields.tipe]?.toString()),
      saldoAwal: parseDouble(json[AccountFields.saldoAwal]),
      ikon: parseString(json[AccountFields.ikon]).isEmpty
          ? 'wallet'
          : parseString(json[AccountFields.ikon]),
      isActive: parseBool(json[AccountFields.isActive], fallback: true),
    );
  }

  Map<String, dynamic> toJson() => {
    AccountFields.id: id,
    AccountFields.nama: nama,
    AccountFields.tipe: tipe.wireValue,
    AccountFields.saldoAwal: saldoAwal,
    AccountFields.ikon: ikon,
    AccountFields.isActive: isActive,
  };

  AccountRecord copyWith({
    String? id,
    String? nama,
    AccountType? tipe,
    double? saldoAwal,
    String? ikon,
    bool? isActive,
  }) {
    return AccountRecord(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      tipe: tipe ?? this.tipe,
      saldoAwal: saldoAwal ?? this.saldoAwal,
      ikon: ikon ?? this.ikon,
      isActive: isActive ?? this.isActive,
    );
  }
}

/// Human-readable label for [AccountType] — UI copy in English while
/// the wire value stays Indonesian.
extension AccountTypeX on AccountType {
  String get label {
    switch (this) {
      case AccountType.tunai:
        return 'Cash';
      case AccountType.bank:
        return 'Bank';
      case AccountType.eWallet:
        return 'E-Wallet';
    }
  }
}
