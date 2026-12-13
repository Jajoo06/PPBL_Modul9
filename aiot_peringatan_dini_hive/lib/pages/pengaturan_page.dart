
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/sensor_cubit.dart';
import '../cubit/sensor_state.dart';
import '../helpers/pengaturan_helper.dart';

class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SensorCubit, SensorState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Pengaturan Ambang Batas',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Atur batas nilai untuk menentukan status peringatan.',
            ),
            const SizedBox(height: 16),

            ...state.ambang.entries.map((entry) {
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.tune),
                  title: Text(
                    entry.key,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'Waspada: ${entry.value.batasWaspada}\n'
                    'Siaga: ${entry.value.batasSiaga}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.edit),
                  onTap: () => _editAmbang(
                    context,
                    entry.key,
                    entry.value,
                  ),
                ),
              );
            }),

            const SizedBox(height: 16),
            const Text(
              'Catatan: Ambang batas harus disesuaikan dengan '
              'satuan sensor dan standar operasional BPBD.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        );
      },
    );
  }

  void _editAmbang(
    BuildContext context,
    String jenis,
    AmbangSensor ambang,
  ) {
    final waspadaController = TextEditingController(
      text: ambang.batasWaspada.toString(),
    );

    final siagaController = TextEditingController(
      text: ambang.batasSiaga.toString(),
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Atur $jenis'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: waspadaController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Batas Waspada',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: siagaController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Batas Siaga',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final waspada = double.tryParse(
                waspadaController.text.replaceAll(',', '.'),
              );

              final siaga = double.tryParse(
                siagaController.text.replaceAll(',', '.'),
              );

              if (waspada == null ||
                  siaga == null ||
                  waspada < 0 ||
                  siaga <= waspada) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Nilai tidak valid. Siaga harus lebih '
                      'besar dari Waspada.',
                    ),
                  ),
                );
                return;
              }

              await context.read<SensorCubit>().ubahAmbang(
                    jenis,
                    waspada,
                    siaga,
                  );

              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Ambang batas berhasil disimpan.'),
                ),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
