
import '../models/pembacaan_sensor.dart';
import '../helpers/pengaturan_helper.dart';

class SensorState {
  final List<PembacaanSensor> dataSensor;
  final Map<String, AmbangSensor> ambang;
  final bool loading;

  SensorState({
    this.dataSensor = const [],
    this.ambang = const {},
    this.loading = true,
  });

  SensorState copyWith({
    List<PembacaanSensor>? dataSensor,
    Map<String, AmbangSensor>? ambang,
    bool? loading,
  }) {
    return SensorState(
      dataSensor: dataSensor ?? this.dataSensor,
      ambang: ambang ?? this.ambang,
      loading: loading ?? this.loading,
    );
  }
}
