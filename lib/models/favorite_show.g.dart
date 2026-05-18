// GENERATED CODE - DO NOT MODIFY BY HAND
// Ini adalah file yang di-generate oleh hive_generator
// Normalnya dibuat dengan: flutter pub run build_runner build
// Kita buat manual agar tidak perlu run build_runner

part of 'favorite_show.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FavoriteShowAdapter extends TypeAdapter<FavoriteShow> {
  @override
  final int typeId = 0;

  @override
  FavoriteShow read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FavoriteShow(
      id: fields[0] as int,
      name: fields[1] as String,
      imageUrl: fields[2] as String?,
      rating: fields[3] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteShow obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.imageUrl)
      ..writeByte(3)
      ..write(obj.rating);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoriteShowAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
