// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'savings_meta_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SavingsMetaRecordAdapter extends TypeAdapter<SavingsMetaRecord> {
  @override
  final typeId = 5;

  @override
  SavingsMetaRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavingsMetaRecord(
      id: fields[0] as String,
      akunId: fields[1] as String,
      nominalTarget: (fields[2] as num?)?.toDouble(),
      warnaHex: fields[3] == null ? '#5B6CFF' : fields[3] as String,
      catatan: fields[4] == null ? '' : fields[4] as String,
      updatedAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SavingsMetaRecord obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.akunId)
      ..writeByte(2)
      ..write(obj.nominalTarget)
      ..writeByte(3)
      ..write(obj.warnaHex)
      ..writeByte(4)
      ..write(obj.catatan)
      ..writeByte(5)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavingsMetaRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
