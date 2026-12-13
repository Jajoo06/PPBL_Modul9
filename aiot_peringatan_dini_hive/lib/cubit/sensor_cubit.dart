
import 'package:flutter_bloc/flutter_bloc.dart';

import '../helpers/hive_helper.dart';
import '../helpers/pengaturan_helper.dart';
import '../models/pembacaan_sensor.dart';
import 'sensor_state.dart';

class SensorCubit extends Cubit<SensorState> {
  final HiveHelper hive;
  final PengaturanHelper pengaturan;

  SensorCubit({
    required this.hive,
    required this.pengaturan,
  }) : super(SensorState());

  Future<void> init() async {
    final data = hive.ambilSemua();
    final ambang = await pengaturan.ambilSemua();

    emit(SensorState(
      dataSensor: data,
      ambang: ambang,
      loading: false,
    ));
  }

  Future<void> tambahPembacaan({
    required String jenisSensor,
    required double nilai,
    required String lokasiPos,
  }) async {
    final data = PembacaanSensor(
      id: DateTime.now().microsecondsSinceEpoch,
      jenisSensor: jenisSensor,
      nilai: nilai,
      lokasiPos: lokasiPos,
      waktu: DateTime.now(),
    );

    await hive.tambah(data);
    await muatUlang();
  }

  Future<void> koreksiNilai(
    int id,
    double nilaiBaru,
  ) async {
    final dataLama =
        state.dataSensor.firstWhere((item) => item.id == id);

    final dataBaru = PembacaanSensor(
      id: dataLama.id,
      jenisSensor: dataLama.jenisSensor,
      nilai: nilaiBaru,
      lokasiPos: dataLama.lokasiPos,
      waktu: dataLama.waktu,
    );

    await hive.update(dataBaru);
    await muatUlang();
  }

  Future<void> hapusPembacaan(int id) async {
    await hive.hapus(id);
    await muatUlang();
  }

  Future<void> ubahAmbang(
    String jenisSensor,
    double waspada,
    double siaga,
  ) async {
    final ambangBaru = Map<String, AmbangSensor>.from(state.ambang);

    ambangBaru[jenisSensor] = AmbangSensor(
      batasWaspada: waspada,
      batasSiaga: siaga,
    );

    await pengaturan.simpan(ambangBaru);

    emit(state.copyWith(ambang: ambangBaru));
  }

  Future<void> muatUlang() async {
    emit(state.copyWith(
      dataSensor: hive.ambilSemua(),
      loading: false,
    ));
  }

  String statusSensor(PembacaanSensor data) {
    final ambang = state.ambang[data.jenisSensor];

    if (ambang == null) return 'Aman';

    if (data.nilai >= ambang.batasSiaga) {
      return 'Siaga';
    }

    if (data.nilai >= ambang.batasWaspada) {
      return 'Waspada';
    }

    return 'Aman';
  }

  String get statusTerbaru {
    if (state.dataSensor.isEmpty) return 'Aman';

    return statusSensor(state.dataSensor.first);
  }
}
