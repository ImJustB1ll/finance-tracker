// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CategoryRecordAdapter extends TypeAdapter<CategoryRecord> {
  @override
  final typeId = 2;

  @override
  CategoryRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CategoryRecord(
      id: fields[0] as String,
      nama: fields[1] as String,
      tipe: fields[2] as CategoryType,
      ikon: fields[3] == null ? 'category' : fields[3] as String,
      warnaHex: fields[4] == null ? '#607D8B' : fields[4] as String,
      isActive: fields[5] == null ? true : fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, CategoryRecord obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nama)
      ..writeByte(2)
      ..write(obj.tipe)
      ..writeByte(3)
      ..write(obj.ikon)
      ..writeByte(4)
      ..write(obj.warnaHex)
      ..writeByte(5)
      ..write(obj.isActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CategoryTypeAdapter extends TypeAdapter<CategoryType> {
  @override
  final typeId = 12;

  @override
  CategoryType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return CategoryType.pemasukan;
      case 1:
        return CategoryType.pengeluaran;
      default:
        return CategoryType.pemasukan;
    }
  }

  @override
  void write(BinaryWriter writer, CategoryType obj) {
    switch (obj) {
      case CategoryType.pemasukan:
        writer.writeByte(0);
      case CategoryType.pengeluaran:
        writer.writeByte(1);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
