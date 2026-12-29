import 'package:flutter/material.dart';

import '../../core/db.dart';
import '../../core/models.dart';
import '../../core/repo.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';
import 'nota_page.dart';

/// N7: detail setoran, foto, status 3 langkah, tombol nota.
/// Juga dipakai petugas (lihat setoran_aksi_page.dart).
class SetoranDetailPage extends StatelessWidget {
  final Setoran setoran;
  const SetoranDetailPage({super.key, required this.setoran});

  Future<List<String>> _urlFoto() async {
    final r = await db
        .from('foto_setoran')
        .select('path')
        .eq('setoran_id', setoran.id)
        .order('path');
    final hasil = <String>[];
    for (final row in r) {
      final u = await db.storage
          .from('foto-setoran')
          .createSignedUrl(row['path'] as String, 3600);
      hasil.add(u);
    }
    return hasil;
  }

  Widget _langkah(String teks, bool aktif) => Expanded(
    child: Column(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: aktif ? Warna.dk : Warna.lt,
          child: Icon(
            Icons.check,
            size: 16,
            color: aktif ? Colors.white : Warna.mu,
          ),
        ),
        const SizedBox(height: 4),
        Text(teks, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = setoran;
    final urutan = ['diajukan', 'dijemput', 'selesai'];
    final idx = urutan.indexOf(s.status);
    return Scaffold(
      appBar: AppBar(title: Text(nomorNota(s.id, s.tanggal))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _langkah('Diajukan', idx >= 0),
              _langkah('Dijemput', idx >= 1),
              _langkah('Selesai', idx >= 2),
            ],
          ),
          const JudulBagian('Rincian'),
          BarisInfo('Jenis', s.jenisNama),
          BarisInfo('Tanggal', tglJam(s.tanggal)),
          if (s.jadwal != null)
            BarisInfo('Jadwal', '${tgl(s.jadwal!.tanggal)}, ${s.jadwal!.jam}'),
          BarisInfo('Estimasi', kg(s.beratEstimasi)),
          if (s.beratAktual != null)
            BarisInfo('Berat aktual', kg(s.beratAktual!)),
          if (s.totalNilai != null)
            BarisInfo('Total nilai', rupiah(s.totalNilai!)),
          if (s.catatan != null) BarisInfo('Catatan', s.catatan!),
          const JudulBagian('Lokasi jemput'),
          PetaMini(lat: s.lat, lng: s.lng),
          const JudulBagian('Foto'),
          FutureBuilder<List<String>>(
            future: _urlFoto(),
            builder: (c, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.data!.isEmpty) return const Text('Tidak ada foto');
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < snap.data!.length; i++)
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FotoViewer(
                            urls: snap.data!,
                            awal: i,
                            judul: nomorNota(s.id, s.tanggal),
                          ),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          snap.data![i],
                          width: 110,
                          height: 110,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          if (s.status == 'selesai') ...[
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => NotaPage(setoran: s)),
              ),
              child: const Text('Lihat Nota'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () async {
                try {
                  final saldo = await Repo.saldo();
                  if (!context.mounted) return;
                  showDialog(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Saldo kamu'),
                      content: Text(
                        rupiah(saldo),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c),
                          child: const Text('Tutup'),
                        ),
                      ],
                    ),
                  );
                } catch (e) {
                  if (context.mounted) {
                    notif(context, pesanError(e), error: true);
                  }
                }
              },
              child: const Text('Lihat saldo'),
            ),
          ],
        ],
      ),
    );
  }
}
