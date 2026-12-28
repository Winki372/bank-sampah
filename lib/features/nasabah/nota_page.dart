import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

/// N8: nota digital. Nomor nota diturunkan dari id setoran.
class NotaPage extends StatelessWidget {
  final Setoran setoran;
  const NotaPage({super.key, required this.setoran});

  @override
  Widget build(BuildContext context) {
    final s = setoran;
    return Scaffold(
      appBar: AppBar(title: const Text('Nota Setoran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      'BANK SAMPAH',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Warna.dk,
                      ),
                    ),
                  ),
                  const Divider(height: 28),
                  BarisInfo('No. nota', nomorNota(s.id, s.tanggal)),
                  BarisInfo('Tanggal', tglJam(s.tanggal)),
                  BarisInfo('Nasabah', s.namaNasabah ?? '-'),
                  const Divider(height: 28),
                  BarisInfo('Jenis', s.jenisNama),
                  BarisInfo('Berat', kg(s.beratAktual ?? 0)),
                  BarisInfo('Harga/kg', rupiah(s.hargaPerKg ?? 0)),
                  const Divider(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        rupiah(s.totalNilai ?? 0),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Warna.dk,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Nilai ini sudah masuk ke saldo kamu.',
                    style: TextStyle(color: Warna.mu),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
