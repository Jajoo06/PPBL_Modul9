import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/theme_cubit.dart';
import '../helpers/pengaturan_helper.dart';

class HalamanPengaturan extends StatefulWidget {
  const HalamanPengaturan({super.key});

  @override
  State<HalamanPengaturan> createState() => _HalamanPengaturanState();
}

class _HalamanPengaturanState extends State<HalamanPengaturan> {
  bool notifikasiAktif = true;
  final _namaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _muatPengaturan();
  }

  Future<void> _muatPengaturan() async {
    final nama = await PengaturanHelper.muatNamaPelapor();
    if (!mounted) return;
    setState(() {
      _namaController.text = nama;
    });
  }

  Future<void> _resetPengaturan() async {
    await PengaturanHelper.resetSemua();
    if (!mounted) return;
    context.read<ThemeCubit>().setDarkMode(false);
    setState(() {
      _namaController.clear();
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: Icon(
              Icons.notifications_outlined,
              color: colorScheme.primary,
            ),
            title: const Text('Notifikasi'),
            subtitle: const Text(
              'Terima informasi terbaru mengenai laporan',
            ),
            value: notifikasiAktif,
            onChanged: (value) {
              setState(() {
                notifikasiAktif = value;
              });
            },
          ),
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              final isDark = themeMode == ThemeMode.dark;
              return SwitchListTile(
                secondary: Icon(
                  isDark ? Icons.dark_mode : Icons.light_mode,
                  color: colorScheme.primary,
                ),
                title: const Text('Mode Gelap'),
                subtitle: Text(
                  isDark ? 'Tampilan gelap aktif' : 'Tampilan terang aktif',
                ),
                value: isDark,
                onChanged: (value) async {
                  context.read<ThemeCubit>().setDarkMode(value);
                  await PengaturanHelper.simpanTemaGelap(value);
                },
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Pelapor',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  onChanged: (nilai) async {
                    await PengaturanHelper.simpanNamaPelapor(nilai);
                  },
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _resetPengaturan,
                  icon: const Icon(Icons.restore),
                  label: const Text('Reset Pengaturan'),
                ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Bahasa'),
            subtitle: const Text('Bahasa Indonesia'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.security),
            title: const Text('Privasi'),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}