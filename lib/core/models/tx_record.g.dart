// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tx_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TransactionRecordAdapter extends TypeAdapter<TransactionRecord> {
  @override
  final typeId = 0;

  @override
  TransactionRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0,
        field1,
        field2,
        field3,
        field4,
        field5,
        field6,
        field7,
        field8,
        field9;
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
        case 6:
          field6 = reader.read();
        case 7:
          field7 = reader.read();
        case 8:
          field8 = reader.read();
        case 9:
          field9 = reader.read();
        default:
          reader.read();
      }
    }
    return TransactionRecord(
      id: field0 as String,
      tanggal: field1 as DateTime,
      tipe: field2 as TxType,
      kategoriId: field3 as String?,
      akunAsalId: field4 as String?,
      akunTujuanId: field5 as String?,
      nominal: (field6 as num).toDouble(),
      catatan: field7 == null ? '' : field7 as String,
      updatedAt: field8 as DateTime,
      hutangId: field9 as String?,
    );
  }

  @override
  void write(BinaryWriter writer, TransactionRecord obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.tanggal)
      ..writeByte(2)
      ..write(obj.tipe)
      ..writeByte(3)
      ..write(obj.kategoriId)
      ..writeByte(4)
      ..write(obj.akunAsalId)
      ..writeByte(5)
      ..write(obj.akunTujuanId)
      ..writeByte(6)
      ..write(obj.nominal)
      ..writeByte(7)
      ..write(obj.catatan)
      ..writeByte(8)
      ..write(obj.updatedAt)
      ..writeByte(9)
      ..write(obj.hutangId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TxTypeAdapter extends TypeAdapter<TxType> {
  @override
  final typeId = 10;

  @override
  TxType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TxType.pemasukan;
      case 1:
        return TxType.pengeluaran;
      case 2:
        return TxType.transfer;
      default:
        return TxType.pemasukan;
    }
  }

  @override
  void write(BinaryWriter writer, TxType obj) {
    switch (obj) {
      case TxType.pemasukan:
        writer.writeByte(0);
      case TxType.pengeluaran:
        writer.writeByte(1);
      case TxType.transfer:
        writer.writeByte(2);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TxTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
