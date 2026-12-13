import 'package:flutter_bloc/flutter_bloc.dart';
import '../db/database_helper.dart';
import '../models/item_laporan.dart';

export '../models/item_laporan.dart';

class LaporanCubit extends Cubit<List<ItemLaporan>> {
  LaporanCubit() : super([]) {
    muatLaporan();
  }

  Future<void> muatLaporan() async {
    final daftar = await DatabaseHelper.instance.ambilSemuaLaporan();
    emit(daftar);
  }

  Future<void> tambahLaporan(String judul, String lokasi) async {
    final nomor = DateTime.now().millisecondsSinceEpoch.toString().substring(9);
    final baru = ItemLaporan(
      id: 'LAP-$nomor',
      judul: judul,
      lokasi: lokasi,
      status: 'Menunggu',
      jumlahDukungan: 0,
    );
    await DatabaseHelper.instance.tambahLaporan(baru);
    await muatLaporan();
  }

  Future<void> tambahDukungan(String id) async {
    final index = state.indexWhere((e) => e.id == id);
    if (index == -1) return;

    final diperbarui = state[index].copyWith(
      jumlahDukungan: state[index].jumlahDukungan + 1,
    );
    await DatabaseHelper.instance.ubahLaporan(diperbarui);
    await muatLaporan();
  }

  Future<void> perbaruiStatus(String id, String statusBaru) async {
    final index = state.indexWhere((e) => e.id == id);
    if (index == -1) return;

    final diperbarui = state[index].copyWith(status: statusBaru);
    await DatabaseHelper.instance.ubahLaporan(diperbarui);
    await muatLaporan();
  }

  // DELETE dari SQLite
  Future<void> hapusLaporan(String id) async {
    await DatabaseHelper.instance.hapusLaporan(id);
    await muatLaporan();
  }
}