
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/sensor_cubit.dart';
import '../cubit/sensor_state.dart';
import '../models/pembacaan_sensor.dart';
import '../widgets/status_badge.dart';

class RiwayatSensorPage extends StatelessWidget {
  const RiwayatSensorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SensorCubit, SensorState>(
      builder: (context, state) {
        final cubit = context.read<SensorCubit>();

        if (state.dataSensor.isEmpty) {
          return const Center(
            child: Text('Belum ada riwayat pembacaan sensor.'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: state.dataSensor.length,
          itemBuilder: (context, index) {
            final data = state.dataSensor[index];

            return Dismissible(
              key: ValueKey(data.id),
              direction: DismissDirection.endToStart,
              background: Container(
                margin: const EdgeInsets.only(bottom: 12),
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.delete,
                  color: Colors.white,
                ),
              ),
              confirmDismiss: (_) async {
                return await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Hapus Pembacaan?'),
                        content: const Text(
                          'Data ini akan dihapus secara permanen.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            child: const Text('Batal'),
                          ),
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, true),
                            child: const Text('Hapus'),
                          ),
                        ],
                      ),
                    ) ??
                    false;
              },
              onDismissed: (_) {
                cubit.hapusPembacaan(data.id);
              },
              child: Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              data.jenisSensor,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ),
                          StatusBadge(
                            status: cubit.statusSensor(data),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit),
                            tooltip: 'Koreksi nilai',
                            onPressed: () => _editNilai(context, data),
                          ),
                        ],
                      ),
                      Text('Lokasi: ${data.lokasiPos}'),
                      const SizedBox(height: 8),
                      Text(
                        'Nilai: ${data.nilai}',
                        style: const TextStyle(fontSize: 20),
                      ),
                      Text(
                        'Waktu: ${data.waktu.day}/'
                        '${data.waktu.month}/${data.waktu.year} '
                        '${data.waktu.hour.toString().padLeft(2, '0')}:'
                        '${data.waktu.minute.toString().padLeft(2, '0')}:'
                        '${data.waktu.second.toString().padLeft(2, '0')}',
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Geser ke kiri untuk menghapus',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _editNilai(
    BuildContext context,
    PembacaanSensor data,
  ) {
    final controller = TextEditingController(
      text: data.nilai.toString(),
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Koreksi Nilai Sensor'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          decoration: const InputDecoration(
            labelText: 'Nilai baru',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nilai = double.tryParse(
                controller.text.replaceAll(',', '.'),
              );

              if (nilai == null || nilai < 0) return;

              await context.read<SensorCubit>().koreksiNilai(
                    data.id,
                    nilai,
                  );

              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
