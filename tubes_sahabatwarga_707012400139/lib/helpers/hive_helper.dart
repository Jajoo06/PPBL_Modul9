import 'package:hive_flutter/hive_flutter.dart';
import '../models/laporan_favorit.dart';

class HiveHelper {
  HiveHelper._();

  static const String namaBoxFavorit = 'favoritLaporanBox';

  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(LaporanFavoritAdapter());
    }
    await Hive.openBox<LaporanFavorit>(namaBoxFavorit);
  }

  static Box<LaporanFavorit> get box =>
      Hive.box<LaporanFavorit>(namaBoxFavorit);
}
