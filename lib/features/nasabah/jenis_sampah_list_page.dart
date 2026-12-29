import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/repo.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

/// N3: daftar jenis sampah + pencarian (F4) + filter kelompok.
class JenisSampahListPage extends StatefulWidget {
  const JenisSampahListPage({super.key});

  @override
  State<JenisSampahListPage> createState() => _JenisSampahListState();
}

class _JenisSampahListState extends State<JenisSampahListPage> {
  late Future<List<JenisSampah>> _future;
  String _kata = '';
  String _kelompok = 'semua';

  @override
  void initState() {
    super.initState();
    _future = Repo.jenisSampah();
  }

  void _muat() => setState(() {
    _future = Repo.jenisSampah();
  });

  void _bukaSheet(JenisSampah j) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        builder: (c, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              j.nama,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              '${j.kategori} · ${j.kelompok}',
              style: const TextStyle(color: Warna.mu),
            ),
            const SizedBox(height: 12),
            Text(
              '${rupiah(j.harga)} / kg',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Warna.dk,
              ),
            ),
            const SizedBox(height: 12),
            Text(j.deskripsi),
            const JudulBagian('Ketentuan pemilahan'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Warna.ylBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(j.ketentuan),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jenis Sampah')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: (v) => setState(() => _kata = v.toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Cari jenis sampah...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final k in ['semua', 'kering', 'basah'])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(k[0].toUpperCase() + k.substring(1)),
                      selected: _kelompok == k,
                      onSelected: (_) => setState(() => _kelompok = k),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncBody<List<JenisSampah>>(
              future: _future,
              onRetry: _muat,
              builder: (data) {
                final hasil = data.where((j) {
                  final cocokKata = j.nama.toLowerCase().contains(_kata);
                  final cocokGrup =
                      _kelompok == 'semua' || j.kelompok == _kelompok;
                  return cocokKata && cocokGrup;
                }).toList();
                if (hasil.isEmpty) {
                  return const KartuKosong(
                    icon: Icons.search_off,
                    judul: 'Tidak ditemukan',
                    pesan: 'Coba kata kunci atau filter yang lain.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => _muat(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: hasil.length,
                    itemBuilder: (c, i) {
                      final j = hasil[i];
                      return Card(
                        color: Colors.white,
                        child: ListTile(
                          onTap: () => _bukaSheet(j),
                          leading: CircleAvatar(
                            backgroundColor: Warna.pale,
                            child: Icon(
                              ikonKategori(j.kategori),
                              color: Warna.dk,
                            ),
                          ),
                          title: Text(
                            j.nama,
                            style: const TextStyle(fontSize: 14),
                          ),
                          subtitle: Text(
                            j.kategori,
                            style: const TextStyle(fontSize: 11),
                          ),
                          trailing: Text(
                            '${rupiah(j.harga)}/kg',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Warna.dk,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
