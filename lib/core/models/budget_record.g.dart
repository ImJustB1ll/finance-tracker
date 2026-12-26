// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BudgetRecordAdapter extends TypeAdapter<BudgetRecord> {
  @override
  final typeId = 4;

  @override
  BudgetRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BudgetRecord(
      id: fields[0] as String,
      periode: fields[1] as String,
      kategoriId: fields[2] as String,
      nominalRencana: (fields[3] as num).toDouble(),
      catatan: fields[4] == null ? '' : fields[4] as String,
      updatedAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, BudgetRecord obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.periode)
      ..writeByte(2)
      ..write(obj.kategoriId)
      ..writeByte(3)
      ..write(obj.nominalRencana)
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
      other is BudgetRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
