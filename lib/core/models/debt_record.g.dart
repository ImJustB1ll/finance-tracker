// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DebtRecordAdapter extends TypeAdapter<DebtRecord> {
  @override
  final typeId = 3;

  @override
  DebtRecord read(BinaryReader reader) {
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
    return DebtRecord(
      id: field0 as String,
      tipe: field1 as DebtType,
      pihak: field2 as String,
      nominalAwal: (field3 as num).toDouble(),
      sisaNominal: (field4 as num).toDouble(),
      tanggalMulai: field5 as DateTime,
      jatuhTempo: field6 as DateTime?,
      status: field7 as DebtStatus,
      catatan: field8 == null ? '' : field8 as String,
      updatedAt: field9 as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DebtRecord obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.tipe)
      ..writeByte(2)
      ..write(obj.pihak)
      ..writeByte(3)
      ..write(obj.nominalAwal)
      ..writeByte(4)
      ..write(obj.sisaNominal)
      ..writeByte(5)
      ..write(obj.tanggalMulai)
      ..writeByte(6)
      ..write(obj.jatuhTempo)
      ..writeByte(7)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.catatan)
      ..writeByte(9)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DebtRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DebtTypeAdapter extends TypeAdapter<DebtType> {
  @override
  final typeId = 13;

  @override
  DebtType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return DebtType.hutang;
      case 1:
        return DebtType.piutang;
      default:
        return DebtType.hutang;
    }
  }

  @override
  void write(BinaryWriter writer, DebtType obj) {
    switch (obj) {
      case DebtType.hutang:
        writer.writeByte(0);
      case DebtType.piutang:
        writer.writeByte(1);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DebtTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DebtStatusAdapter extends TypeAdapter<DebtStatus> {
  @override
  final typeId = 14;

  @override
  DebtStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return DebtStatus.belumLunas;
      case 1:
        return DebtStatus.lunas;
      default:
        return DebtStatus.belumLunas;
    }
  }

  @override
  void write(BinaryWriter writer, DebtStatus obj) {
    switch (obj) {
      case DebtStatus.belumLunas:
        writer.writeByte(0);
      case DebtStatus.lunas:
        writer.writeByte(1);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DebtStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
