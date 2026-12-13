
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/sensor_cubit.dart';
import '../cubit/sensor_state.dart';
import '../widgets/sensor_card.dart';

class MonitoringPage extends StatelessWidget {
  const MonitoringPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SensorCubit, SensorState>(
      builder: (context, state) {
        final cubit = context.read<SensorCubit>();

        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Monitoring Sensor',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pantau kondisi sensor pada titik rawan bencana.',
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _tambahData(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Input Pembacaan Sensor'),
                ),
              ),

              const SizedBox(height: 20),

              if (state.dataSensor.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Column(
                    children: [
                      Icon(
                        Icons.sensors_off,
                        size: 60,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text('Belum ada pembacaan sensor.'),
                    ],
                  ),
                ),

              ...state.dataSensor.take(10).map(
                (data) => SensorCard(
                  data: data,
                  status: cubit.statusSensor(data),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _tambahData(BuildContext context) {
    final cubit = context.read<SensorCubit>();
    final messenger = ScaffoldMessenger.of(context);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _DialogInputSensor(
          cubit: cubit,
          messenger: messenger,
        );
      },
    );
  }
}

class _DialogInputSensor extends StatefulWidget {
  final SensorCubit cubit;
  final ScaffoldMessengerState messenger;

  const _DialogInputSensor({
    required this.cubit,
    required this.messenger,
  });

  @override
  State<_DialogInputSensor> createState() => _DialogInputSensorState();
}

class _DialogInputSensorState extends State<_DialogInputSensor> {
  String _jenisSensor = 'Ketinggian Air';
  final TextEditingController _nilaiController = TextEditingController();
  final TextEditingController _lokasiController = TextEditingController();
  bool _sedangMenyimpan = false;

  @override
  void dispose() {
    _nilaiController.dispose();
    _lokasiController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final nilai = double.tryParse(
      _nilaiController.text.trim().replaceAll(',', '.'),
    );
    final lokasi = _lokasiController.text.trim();

    if (nilai == null || nilai < 0 || lokasi.isEmpty) {
      widget.messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Masukkan nilai sensor dan lokasi dengan benar.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _sedangMenyimpan = true;
    });

    try {
      await widget.cubit.tambahPembacaan(
        jenisSensor: _jenisSensor,
        nilai: nilai,
        lokasiPos: lokasi,
      );

      if (!mounted) return;

      Navigator.pop(context);

      widget.messenger.showSnackBar(
        const SnackBar(
          content: Text('Pembacaan sensor berhasil disimpan!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _sedangMenyimpan = false;
        });
      }

      widget.messenger.showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data: $e'),
          backgroundColor: Colors.red,
        ),
      );

      debugPrint('Error penyimpanan sensor: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Input Sensor'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _jenisSensor,
              decoration: const InputDecoration(
                labelText: 'Jenis Sensor',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Ketinggian Air',
                  child: Text('Ketinggian Air'),
                ),
                DropdownMenuItem(
                  value: 'Pergeseran Tanah',
                  child: Text('Pergeseran Tanah'),
                ),
                DropdownMenuItem(
                  value: 'Curah Hujan',
                  child: Text('Curah Hujan'),
                ),
              ],
              onChanged: _sedangMenyimpan
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() {
                          _jenisSensor = value;
                        });
                      }
                    },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nilaiController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Nilai Sensor',
                hintText: 'Masukkan nilai sensor',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _lokasiController,
              decoration: const InputDecoration(
                labelText: 'Lokasi Pos',
                hintText: 'Contoh: Pos Sungai Cikapundung',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sedangMenyimpan ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _sedangMenyimpan ? null : _simpan,
          child: _sedangMenyimpan
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}
