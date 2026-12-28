import 'package:flutter/material.dart';

import '../../core/db.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

/// P9 (F5): ringkasan untuk admin/petugas, dihitung oleh database.
class RingkasanPage extends StatefulWidget {
  const RingkasanPage({super.key});

  @override
  State<RingkasanPage> createState() => _RingkasanState();
}

class _RingkasanState extends State<RingkasanPage> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _muat();
  }

  Future<Map<String, dynamic>> _muat() async {
    final r = await db.rpc('ringkasan');
    return Map<String, dynamic>.from(r as Map);
  }

  void _segarkan() => setState(() => _future = _muat());

  Widget _kotak(String label, String nilai, {Color? warna}) {
    return Card(
      color: warna ?? Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: Warna.mu, fontSize: 12)),
            const SizedBox(height: 4),
            Text(nilai,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ringkasan')),
      body: AsyncBody<Map<String, dynamic>>(
        future: _future,
        onRetry: _segarkan,
        builder: (m) {
          final berat = (m['berat_per_jenis'] as List)
              .cast<Map<String, dynamic>>();
          return RefreshIndicator(
            onRefresh: () async => _segarkan(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.9,
                  children: [
                    _kotak('Total setoran', '${m['total_setoran']}'),
                    _kotak('Diajukan', '${m['diajukan']}'),
                    _kotak('Dijemput', '${m['dijemput']}'),
                    _kotak('Selesai', '${m['selesai']}'),
                    _kotak('Pencairan diajukan',
                        '${m['pencairan_diajukan']}'),
                    _kotak('Pencairan selesai',
                        '${m['pencairan_selesai']}'),
                  ],
                ),
                _kotak('Total dicairkan',
                    rupiah((m['total_dicairkan'] as num))),
                const JudulBagian('Berat sampah per jenis (setoran selesai)'),
                if (berat.isEmpty)
                  const KartuKosong(
                    icon: Icons.scale,
                    judul: 'Belum ada data',
                    pesan: 'Muncul setelah ada setoran selesai.',
                  )
                else
                  for (final b in berat)
                    Card(
                      color: Colors.white,
                      child: ListTile(
                        title: Text(b['nama'] as String),
                        trailing: Text(kg((b['berat'] as num).toDouble()),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
