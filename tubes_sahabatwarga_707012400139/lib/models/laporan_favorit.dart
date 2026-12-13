import 'package:hive/hive.dart';

part 'laporan_favorit.g.dart';

@HiveType(typeId: 0)
class LaporanFavorit extends HiveObject {
  @HiveField(0)
  late String idLaporan;

  @HiveField(1)
  late String judul;

  @HiveField(2)
  late String lokasi;

  @HiveField(3)
  late String status;

  @HiveField(4)
  String catatan = '';

  LaporanFavorit({
    required this.idLaporan,
    required this.judul,
    required this.lokasi,
    required this.status,
    this.catatan = '',
  });
}
