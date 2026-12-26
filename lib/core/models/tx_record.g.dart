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
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TransactionRecord(
      id: fields[0] as String,
      tanggal: fields[1] as DateTime,
      tipe: fields[2] as TxType,
      kategoriId: fields[3] as String?,
      akunAsalId: fields[4] as String?,
      akunTujuanId: fields[5] as String?,
      nominal: (fields[6] as num).toDouble(),
      catatan: fields[7] == null ? '' : fields[7] as String,
      updatedAt: fields[8] as DateTime,
      hutangId: fields[9] as String?,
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
