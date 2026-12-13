import 'package:shared_preferences/shared_preferences.dart';

class PengaturanHelper {
  PengaturanHelper._();

  static const String kunciTemaGelap = 'tema_gelap';
  static const String kunciNamaPelapor = 'nama_pelapor';

  static Future<bool> muatTemaGelap() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(kunciTemaGelap) ?? false;
  }

  static Future<void> simpanTemaGelap(bool aktif) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kunciTemaGelap, aktif);
  }

  static Future<String> muatNamaPelapor() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(kunciNamaPelapor) ?? '';
  }

  static Future<void> simpanNamaPelapor(String nama) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kunciNamaPelapor, nama);
  }

  static Future<void> resetSemua() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(kunciTemaGelap);
    await prefs.remove(kunciNamaPelapor);
  }
}
