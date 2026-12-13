
import 'package:hive_flutter/hive_flutter.dart';

import '../models/pembacaan_sensor.dart';

class HiveHelper {
  HiveHelper._();

  static final HiveHelper instance = HiveHelper._();

  static const String boxName = 'pembacaanSensorBox';

  late Box<PembacaanSensor> pembacaanSensorBox;

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PembacaanSensorAdapter());
    }

    pembacaanSensorBox =
        await Hive.openBox<PembacaanSensor>(boxName);
  }

  // CREATE
  Future<void> tambah(PembacaanSensor data) async {
    await pembacaanSensorBox.put(
      data.id.toString(),
      data,
    );
  }

  // READ
  List<PembacaanSensor> ambilSemua() {
    final data = pembacaanSensorBox.values.toList();

    data.sort(
      (a, b) => b.waktu.compareTo(a.waktu),
    );

    return data;
  }

  // UPDATE
  Future<void> update(PembacaanSensor data) async {
    await pembacaanSensorBox.put(
      data.id.toString(),
      data,
    );
  }

  // DELETE
  Future<void> hapus(int id) async {
    await pembacaanSensorBox.delete(
      id.toString(),
    );
  }
}
