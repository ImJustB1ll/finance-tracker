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
    return SavingsMetaRecord(
      id: field0 as String,
      akunId: field1 as String,
      nominalTarget: (field2 as num?)?.toDouble(),
      warnaHex: field3 == null ? '#5B6CFF' : field3 as String,
      catatan: field4 == null ? '' : field4 as String,
      updatedAt: field5 as DateTime,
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
