import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/db.dart';
import '../../core/models.dart';
import '../../core/repo.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

/// P1-P3: CRUD master data jenis sampah (F2) oleh petugas.
class JenisSampahCrudPage extends StatefulWidget {
  const JenisSampahCrudPage({super.key});

  @override
  State<JenisSampahCrudPage> createState() => _JenisSampahCrudState();
}

class _JenisSampahCrudState extends State<JenisSampahCrudPage> {
  late Future<List<JenisSampah>> _future;
  String _kata = '';

  @override
  void initState() {
    super.initState();
    _future = Repo.jenisSampah();
  }

  void _muat() => setState(() {
    _future = Repo.jenisSampah();
  });

  Future<void> _form([JenisSampah? j]) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (c) => _FormJenisSheet(jenis: j),
    );
    if (ok == true) _muat();
  }

  Future<void> _hapus(JenisSampah j) async {
    final ya = await konfirmasi(
      context,
      'Hapus jenis sampah',
      'Hapus "${j.nama}"?',
    );
    if (!ya) return;
    try {
      await db.from('jenis_sampah').delete().eq('id', j.id);
      if (mounted) notif(context, 'Dihapus.');
    } on PostgrestException catch (e) {
      if (e.code == '23503') {
        // Sudah dipakai di setoran: nonaktifkan agar riwayat aman.
        await db.from('jenis_sampah').update({'aktif': false}).eq('id', j.id);
        if (mounted) {
          notif(context, 'Sudah dipakai di setoran, jadi dinonaktifkan.');
        }
      } else if (mounted) {
        notif(context, pesanError(e), error: true);
      }
    } catch (e) {
      if (mounted) notif(context, pesanError(e), error: true);
    }
    _muat();
  }

  void _detail(JenisSampah j) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (c) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              j.nama,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            Text(
              '${j.kategori} · ${rupiah(j.harga)}/kg',
              style: const TextStyle(color: Warna.mu),
            ),
            const SizedBox(height: 8),
            Text(j.deskripsi),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(c);
                      _hapus(j);
                    },
                    child: const Text(
                      'Hapus',
                      style: TextStyle(color: Warna.red),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(c);
                      _form(j);
                    },
                    child: const Text('Ubah'),
                  ),
                ),
              ],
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        backgroundColor: Warna.yl,
        foregroundColor: Warna.tx,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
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
          Expanded(
            child: AsyncBody<List<JenisSampah>>(
              future: _future,
              onRetry: _muat,
              builder: (data) {
                final hasil = data
                    .where((j) => j.nama.toLowerCase().contains(_kata))
                    .toList();
                if (hasil.isEmpty) {
                  return const KartuKosong(
                    icon: Icons.recycling,
                    judul: 'Belum ada data',
                    pesan: 'Tekan Tambah untuk membuat jenis sampah.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => _muat(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                    itemCount: hasil.length,
                    itemBuilder: (c, i) {
                      final j = hasil[i];
                      return Card(
                        color: Colors.white,
                        child: ListTile(
                          onTap: () => _detail(j),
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

class _FormJenisSheet extends StatefulWidget {
  final JenisSampah? jenis;
  const _FormJenisSheet({this.jenis});

  @override
  State<_FormJenisSheet> createState() => _FormJenisState();
}

class _FormJenisState extends State<_FormJenisSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _harga;
  late final TextEditingController _desk;
  late Future<List<Kategori>> _kat;
  int? _kategoriId;
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    final j = widget.jenis;
    _nama = TextEditingController(text: j?.nama ?? '');
    _harga = TextEditingController(text: j == null ? '' : '${j.harga}');
    _desk = TextEditingController(text: j?.deskripsi ?? '');
    _kategoriId = j?.kategoriId;
    _kat = Repo.kategori();
  }

  @override
  void dispose() {
    _nama.dispose();
    _harga.dispose();
    _desk.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    if (_kategoriId == null) {
      notif(context, 'Pilih kategori dahulu.', error: true);
      return;
    }
    setState(() => _sibuk = true);
    final data = {
      'kategori_id': _kategoriId,
      'nama': _nama.text.trim(),
      'harga_per_kg': int.parse(_harga.text.trim()),
      'deskripsi': _desk.text.trim(),
    };
    try {
      if (widget.jenis == null) {
        await db.from('jenis_sampah').insert(data);
      } else {
        await db.from('jenis_sampah').update(data).eq('id', widget.jenis!.id);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _sibuk = false);
        notif(context, pesanError(e), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: KerangkaSheet(
        judul: widget.jenis == null ? 'Tambah Jenis' : 'Ubah Jenis',
        labelAksi: 'Simpan',
        sibuk: _sibuk,
        onAksi: _simpan,
        isi: [
          FutureBuilder<List<Kategori>>(
            future: _kat,
            builder: (c, s) {
              final list = s.data ?? <Kategori>[];
              return PilihanField<int>(
                label: 'Kategori',
                value: _kategoriId,
                items: [
                  for (final k in list)
                    DropdownMenuItem(value: k.id, child: Text(k.nama)),
                ],
                onChanged: (v) => setState(() => _kategoriId = v),
              );
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _nama,
            decoration: const InputDecoration(labelText: 'Nama'),
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _harga,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Harga per kg (Rp)'),
            validator: (v) {
              final n = int.tryParse((v ?? '').trim());
              if (n == null) return 'Isi angka tanpa titik';
              if (n < 0) return 'Tidak boleh negatif';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _desk,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Deskripsi'),
          ),
        ],
      ),
    );
  }
}
