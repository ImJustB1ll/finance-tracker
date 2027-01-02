// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AccountRecordAdapter extends TypeAdapter<AccountRecord> {
  @override
  final typeId = 1;

  @override
  AccountRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0, field1, field2, field3, field4, field5;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 1:
          field1 = reader.read();
        case 2:
          field2 = reader.read();
        case 3:
          field3 = reader.read();
        case 4:
          field4 = reader.read();
        case 5:
          field5 = reader.read();
        default:
          reader.read();
      }
    }
    return AccountRecord(
      id: field0 as String,
      nama: field1 as String,
      tipe: field2 as AccountType,
      saldoAwal: (field3 as num).toDouble(),
      ikon: field4 == null ? 'wallet' : field4 as String,
      isActive: field5 == null ? true : field5 as bool,
    );
  }

  @override
  void write(BinaryWriter writer, AccountRecord obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nama)
      ..writeByte(2)
      ..write(obj.tipe)
      ..writeByte(3)
      ..write(obj.saldoAwal)
      ..writeByte(4)
      ..write(obj.ikon)
      ..writeByte(5)
      ..write(obj.isActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AccountRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AccountTypeAdapter extends TypeAdapter<AccountType> {
  @override
  final typeId = 11;

  @override
  AccountType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return AccountType.tunai;
      case 1:
        return AccountType.bank;
      case 2:
        return AccountType.eWallet;
      default:
        return AccountType.tunai;
    }
  }

  @override
  void write(BinaryWriter writer, AccountType obj) {
    switch (obj) {
      case AccountType.tunai:
        writer.writeByte(0);
      case AccountType.bank:
        writer.writeByte(1);
      case AccountType.eWallet:
        writer.writeByte(2);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AccountTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
