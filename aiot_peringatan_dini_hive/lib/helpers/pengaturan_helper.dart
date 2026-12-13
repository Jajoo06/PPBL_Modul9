
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AmbangSensor {
  final double batasWaspada;
  final double batasSiaga;

  AmbangSensor({
    required this.batasWaspada,
    required this.batasSiaga,
  });
}

class PengaturanHelper {
  static const String _key = 'ambang_sensor';

  static Map<String, AmbangSensor> defaultAmbang = {
    'Ketinggian Air': AmbangSensor(
      batasWaspada: 100,
      batasSiaga: 200,
    ),
    'Pergeseran Tanah': AmbangSensor(
      batasWaspada: 5,
      batasSiaga: 10,
    ),
    'Curah Hujan': AmbangSensor(
      batasWaspada: 50,
      batasSiaga: 100,
    ),
  };

  Future<Map<String, AmbangSensor>> ambilSemua() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);

    if (jsonString == null) {
      return Map<String, AmbangSensor>.from(defaultAmbang);
    }

    final Map<String, dynamic> data = jsonDecode(jsonString);

    final hasil = <String, AmbangSensor>{};

    for (final jenis in defaultAmbang.keys) {
      final item = data[jenis];

      if (item != null) {
        hasil[jenis] = AmbangSensor(
          batasWaspada: (item['waspada'] as num).toDouble(),
          batasSiaga: (item['siaga'] as num).toDouble(),
        );
      } else {
        hasil[jenis] = defaultAmbang[jenis]!;
      }
    }

    return hasil;
  }

  Future<void> simpan(
    Map<String, AmbangSensor> ambang,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final data = <String, dynamic>{};

    ambang.forEach((jenis, nilai) {
      data[jenis] = {
        'waspada': nilai.batasWaspada,
        'siaga': nilai.batasSiaga,
      };
    });

    await prefs.setString(_key, jsonEncode(data));
  }
}
