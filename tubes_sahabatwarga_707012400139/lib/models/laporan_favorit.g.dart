// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'laporan_favorit.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LaporanFavoritAdapter extends TypeAdapter<LaporanFavorit> {
  @override
  final int typeId = 0;

  @override
  LaporanFavorit read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LaporanFavorit(
      idLaporan: fields[0] as String,
      judul: fields[1] as String,
      lokasi: fields[2] as String,
      status: fields[3] as String,
      catatan: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, LaporanFavorit obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.idLaporan)
      ..writeByte(1)
      ..write(obj.judul)
      ..writeByte(2)
      ..write(obj.lokasi)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.catatan);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LaporanFavoritAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
