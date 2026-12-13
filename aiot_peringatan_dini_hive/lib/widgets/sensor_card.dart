
import 'package:flutter/material.dart';

import '../models/pembacaan_sensor.dart';
import 'status_badge.dart';

class SensorCard extends StatelessWidget {
  final PembacaanSensor data;
  final String status;

  const SensorCard({
    super.key,
    required this.data,
    required this.status,
  });

  IconData get icon {
    switch (data.jenisSensor) {
      case 'Ketinggian Air':
        return Icons.water;
      case 'Pergeseran Tanah':
        return Icons.landscape;
      default:
        return Icons.cloud;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              child: Icon(icon),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.jenisSensor,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(data.lokasiPos),
                  const SizedBox(height: 8),
                  Text(
                    '${data.nilai} '
                    '${data.jenisSensor == 'Ketinggian Air' ? 'cm' : data.jenisSensor == 'Curah Hujan' ? 'mm' : 'mm'}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${data.waktu.day}/${data.waktu.month}/${data.waktu.year} '
                    '${data.waktu.hour.toString().padLeft(2, '0')}:'
                    '${data.waktu.minute.toString().padLeft(2, '0')}',
                  ),
                ],
              ),
            ),
            StatusBadge(status: status),
          ],
        ),
      ),
    );
  }
}
