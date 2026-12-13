
import 'package:hive/hive.dart';

class PembacaanSensor {
  final int id;
  final String jenisSensor;
  final double nilai;
  final String lokasiPos;
  final DateTime waktu;

  PembacaanSensor({
    required this.id,
    required this.jenisSensor,
    required this.nilai,
    required this.lokasiPos,
    required this.waktu,
  });
}

class PembacaanSensorAdapter extends TypeAdapter<PembacaanSensor> {
  @override
  final int typeId = 0;

  @override
  PembacaanSensor read(BinaryReader reader) {
    final jumlahField = reader.readByte();
    final fields = <int, dynamic>{};

    for (int i = 0; i < jumlahField; i++) {
      fields[reader.readByte()] = reader.read();
    }

    return PembacaanSensor(
      id: fields[0] as int,
      jenisSensor: fields[1] as String,
      nilai: fields[2] as double,
      lokasiPos: fields[3] as String,
      waktu: DateTime.fromMillisecondsSinceEpoch(fields[4] as int),
    );
  }

  @override
  void write(BinaryWriter writer, PembacaanSensor obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.jenisSensor)
      ..writeByte(2)
      ..write(obj.nilai)
      ..writeByte(3)
      ..write(obj.lokasiPos)
      ..writeByte(4)
      ..write(obj.waktu.millisecondsSinceEpoch);
  }
}
