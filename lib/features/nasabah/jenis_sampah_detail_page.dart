import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

/// N4b: detail penuh satu jenis sampah (data dikirim lewat constructor).
class JenisSampahDetailPage extends StatelessWidget {
  final JenisSampah jenis;
  const JenisSampahDetailPage({super.key, required this.jenis});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(jenis.nama)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            '${rupiah(jenis.harga)} / kg',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Warna.dk,
            ),
          ),
          const SizedBox(height: 8),
          BarisInfo('Kategori', jenis.kategori),
          BarisInfo('Kelompok', jenis.kelompok),
          const JudulBagian('Deskripsi'),
          Text(jenis.deskripsi.isEmpty ? '-' : jenis.deskripsi),
          const JudulBagian('Ketentuan pemilahan'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Warna.ylBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(jenis.ketentuan),
          ),
        ],
      ),
    );
  }
}
