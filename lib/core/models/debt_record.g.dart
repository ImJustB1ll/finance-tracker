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
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DebtRecord(
      id: fields[0] as String,
      tipe: fields[1] as DebtType,
      pihak: fields[2] as String,
      nominalAwal: (fields[3] as num).toDouble(),
      sisaNominal: (fields[4] as num).toDouble(),
      tanggalMulai: fields[5] as DateTime,
      jatuhTempo: fields[6] as DateTime?,
      status: fields[7] as DebtStatus,
      catatan: fields[8] == null ? '' : fields[8] as String,
      updatedAt: fields[9] as DateTime,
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
