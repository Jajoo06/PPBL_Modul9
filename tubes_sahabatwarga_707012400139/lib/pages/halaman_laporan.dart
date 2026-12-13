import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../cubit/laporan_cubit.dart';
import '../helpers/hive_helper.dart';
import '../models/laporan_favorit.dart';
import '../navigation/app_routes.dart';

class HalamanLaporan extends StatelessWidget {
  const HalamanLaporan({super.key});

  Future<void> _tampilkanDialogTambah(BuildContext context) async {
    final judulController = TextEditingController();
    final lokasiController = TextEditingController();

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat Laporan Baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: judulController,
              decoration: const InputDecoration(labelText: 'Judul Laporan'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: lokasiController,
              decoration: const InputDecoration(labelText: 'Lokasi'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (simpan == true &&
        context.mounted &&
        judulController.text.trim().isNotEmpty &&
        lokasiController.text.trim().isNotEmpty) {
      await context.read<LaporanCubit>().tambahLaporan(
            judulController.text.trim(),
            lokasiController.text.trim(),
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Laporan berhasil disimpan ke SQLite.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _tampilkanDialogTambah(context),
        icon: const Icon(Icons.add),
        label: const Text('Laporan'),
      ),
      body: BlocBuilder<LaporanCubit, List<ItemLaporan>>(
        builder: (context, daftarLaporan) {
          if (daftarLaporan.isEmpty) {
            return const Center(child: Text('Belum ada laporan warga.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: daftarLaporan.length,
            itemBuilder: (context, index) {
              final laporan = daftarLaporan[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            laporan.id,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Row(
                            children: [
                              Chip(
                                label: Text(
                                  laporan.status,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                padding: EdgeInsets.zero,
                              ),
                              ValueListenableBuilder<Box<LaporanFavorit>>(
                                valueListenable: HiveHelper.box.listenable(),
                                builder: (context, box, _) {
                                  final isFavorit = box.containsKey(laporan.id);
                                  return IconButton(
                                    tooltip: isFavorit
                                        ? 'Hapus dari favorit'
                                        : 'Tandai favorit',
                                    icon: Icon(
                                      isFavorit
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isFavorit ? Colors.red : null,
                                    ),
                                    onPressed: () async {
                                      if (isFavorit) {
                                        await box.delete(laporan.id);
                                      } else {
                                        await box.put(
                                          laporan.id,
                                          LaporanFavorit(
                                            idLaporan: laporan.id,
                                            judul: laporan.judul,
                                            lokasi: laporan.lokasi,
                                            status: laporan.status,
                                          ),
                                        );
                                      }
                                    },
                                  );
                                },
                              ),
                              IconButton(
                                tooltip: 'Hapus Laporan',
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: colorScheme.error,
                                ),
                                onPressed: () {
                                  context
                                      .read<LaporanCubit>()
                                      .hapusLaporan(laporan.id);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      Text(
                        laporan.judul,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        laporan.lokasi,
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              context
                                  .read<LaporanCubit>()
                                  .tambahDukungan(laporan.id);
                            },
                            icon: const Icon(Icons.thumb_up, size: 16),
                            label: Text('Dukung (${laporan.jumlahDukungan})'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.detailLaporan,
                                arguments: laporan.id,
                              );
                            },
                            child: const Text('Lihat Detail'),
                          ),
                        ],
                      ),
                    ],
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