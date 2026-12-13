import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../helpers/hive_helper.dart';
import '../models/laporan_favorit.dart';

class HalamanFavorit extends StatelessWidget {
  const HalamanFavorit({super.key});

  Future<void> _ubahCatatan(LaporanFavorit favorit, String catatanBaru) async {
    favorit.catatan = catatanBaru;
    await favorit.save();
  }

  Future<void> _tampilkanDialogUbah(
    BuildContext context,
    LaporanFavorit favorit,
  ) async {
    final controller = TextEditingController(text: favorit.catatan);
    final catatanBaru = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah Catatan'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Catatan pribadi',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (catatanBaru != null) {
      await _ubahCatatan(favorit, catatanBaru);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Favorit')),
      body: ValueListenableBuilder<Box<LaporanFavorit>>(
        valueListenable: HiveHelper.box.listenable(),
        builder: (context, box, _) {
          final daftarFavorit = box.values.toList();
          if (daftarFavorit.isEmpty) {
            return const Center(
              child: Text('Belum ada laporan favorit'),
            );
          }
          return ListView.builder(
            itemCount: daftarFavorit.length,
            itemBuilder: (context, index) {
              final favorit = daftarFavorit[index];
              final subtitleText = favorit.catatan.isNotEmpty
                  ? '${favorit.lokasi} • ${favorit.status}\nCatatan: ${favorit.catatan}'
                  : '${favorit.lokasi} • ${favorit.status}';
              return Dismissible(
                key: ValueKey(favorit.idLaporan),
                direction: DismissDirection.endToStart,
                onDismissed: (_) async {
                  await favorit.delete();
                },
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: ListTile(
                  leading: const Icon(Icons.favorite, color: Colors.red),
                  title: Text(favorit.judul),
                  subtitle: Text(subtitleText),
                  isThreeLine: favorit.catatan.isNotEmpty,
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    tooltip: 'Ubah catatan',
                    onPressed: () => _tampilkanDialogUbah(context, favorit),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
