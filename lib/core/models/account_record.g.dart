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
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AccountRecord(
      id: fields[0] as String,
      nama: fields[1] as String,
      tipe: fields[2] as AccountType,
      saldoAwal: (fields[3] as num).toDouble(),
      ikon: fields[4] == null ? 'wallet' : fields[4] as String,
      isActive: fields[5] == null ? true : fields[5] as bool,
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
