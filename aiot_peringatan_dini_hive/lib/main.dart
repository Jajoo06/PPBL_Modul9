
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/sensor_cubit.dart';
import 'cubit/sensor_state.dart';
import 'helpers/hive_helper.dart';
import 'helpers/pengaturan_helper.dart';
import 'pages/monitoring_page.dart';
import 'pages/riwayat_sensor_page.dart';
import 'pages/pengaturan_page.dart';
import 'themes/app_theme.dart';
import 'widgets/status_badge.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final hive = HiveHelper.instance;
  await hive.init();

  final cubit = SensorCubit(
    hive: hive,
    pengaturan: PengaturanHelper(),
  );

  await cubit.init();

  runApp(
    BlocProvider.value(
      value: cubit,
      child: const AplikasiPeringatanDini(),
    ),
  );
}

class AplikasiPeringatanDini extends StatelessWidget {
  const AplikasiPeringatanDini({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AIoT Peringatan Dini',
      theme: AppTheme.lightTheme,
      home: const HalamanUtama(),
    );
  }
}

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int halamanAktif = 0;

  final List<Widget> halaman = const [
    MonitoringPage(),
    RiwayatSensorPage(),
    PengaturanPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SensorCubit, SensorState>(
      builder: (context, state) {
        final cubit = context.read<SensorCubit>();

        return Scaffold(
          appBar: AppBar(
            title: const Text('AIoT Peringatan Dini'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: StatusBadge(
                    status: cubit.statusTerbaru,
                  ),
                ),
              ),
            ],
          ),
          body: IndexedStack(
            index: halamanAktif,
            children: halaman,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: halamanAktif,
            onDestinationSelected: (index) {
              setState(() {
                halamanAktif = index;
              });
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.sensors),
                label: 'Monitoring',
              ),
              NavigationDestination(
                icon: Icon(Icons.history),
                label: 'Riwayat',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings),
                label: 'Pengaturan',
              ),
            ],
          ),
        );
      },
    );
  }
}
