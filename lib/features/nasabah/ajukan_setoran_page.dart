import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/db.dart';
import '../../core/lokasi.dart';
import '../../core/models.dart';
import '../../core/repo.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

class _Opsi {
  final List<JenisSampah> jenis;
  final List<Jadwal> jadwal;
  _Opsi(this.jenis, this.jadwal);
}

/// N5: form ajukan setoran (GPS + kamera + upload ke Storage).
class AjukanSetoranPage extends StatefulWidget {
  final VoidCallback onBerhasil;
  const AjukanSetoranPage({super.key, required this.onBerhasil});

  @override
  State<AjukanSetoranPage> createState() => _AjukanSetoranState();
}

class _AjukanSetoranState extends State<AjukanSetoranPage> {
  final _form = GlobalKey<FormState>();
  final _berat = TextEditingController();
  final _picker = ImagePicker();
  late Future<_Opsi> _future;

  int? _jenisId;
  int? _jadwalId;
  double? _lat, _lng;
  int _gpsKe = 0; // peta dibangun ulang tiap kali GPS diambil
  bool _geserPeta = false; // halaman tidak ikut bergulir saat peta digeser
  final List<XFile> _foto = [];
  bool _dipilah = false;
  bool _ambilGps = false;
  bool _kirim = false;

  @override
  void initState() {
    super.initState();
    _future = _muat();
  }

  @override
  void dispose() {
    _berat.dispose();
    super.dispose();
  }

  Future<_Opsi> _muat() async {
    final j = await Repo.jenisSampah();
    final d = await Repo.jadwal();
    return _Opsi(j, d);
  }

  Future<void> _lokasi() async {
    setState(() => _ambilGps = true);
    try {
      final p = await ambilLokasi();
      setState(() {
        _gpsKe++;
        _lat = p.latitude;
        _lng = p.longitude;
      });
    } catch (e) {
      if (mounted) notif(context, pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _ambilGps = false);
    }
  }

  Future<void> _ambilFoto() async {
    if (_foto.length >= 3) return;
    try {
      final x = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1280,
        imageQuality: 70,
      );
      if (x == null) return;
      final ukuran = await x.length();
      if (ukuran > 2 * 1024 * 1024) {
        throw AppError('Foto lebih dari 2 MB. Ambil ulang.');
      }
      setState(() => _foto.add(x));
    } catch (e) {
      if (mounted) notif(context, pesanError(e), error: true);
    }
  }

  void _lihatKetentuan(List<JenisSampah> semua) {
    final j = semua.where((e) => e.id == _jenisId);
    final teks = j.isEmpty
        ? 'Pilih jenis sampah dahulu untuk melihat ketentuannya.'
        : j.first.ketentuan;
    showModalBottomSheet(
      context: context,
      builder: (c) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ketentuan Pemilahan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(teks),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Mengerti'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_jenisId == null || _jadwalId == null) {
      notif(context, 'Pilih jenis sampah dan jadwal dahulu.', error: true);
      return;
    }
    if (_lat == null || _lng == null) {
      notif(context, 'Ambil lokasi penjemputan dahulu.', error: true);
      return;
    }
    if (_foto.isEmpty) {
      notif(context, 'Ambil minimal 1 foto sampah.', error: true);
      return;
    }
    if (!_dipilah) {
      notif(context, 'Centang pernyataan sampah sudah dipilah.', error: true);
      return;
    }
    setState(() => _kirim = true);
    try {
      final id = await db.rpc(
        'ajukan_setoran',
        params: {
          'p_jenis': _jenisId,
          'p_jadwal': _jadwalId,
          'p_berat': double.parse(_berat.text.replaceAll(',', '.')),
          'p_lat': _lat,
          'p_lng': _lng,
        },
      );
      final uid = db.auth.currentUser!.id;
      for (var i = 0; i < _foto.length; i++) {
        final path = '$uid/$id/${i + 1}.jpg';
        await db.storage
            .from('foto-setoran')
            .upload(
              path,
              File(_foto[i].path),
              fileOptions: const FileOptions(
                contentType: 'image/jpeg',
                upsert: true,
              ),
            );
        await db.from('foto_setoran').insert({'setoran_id': id, 'path': path});
      }
      if (!mounted) return;
      notif(context, 'Setoran berhasil diajukan.');
      widget.onBerhasil();
    } catch (e) {
      if (mounted) notif(context, pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _kirim = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Setoran')),
      body: AsyncBody<_Opsi>(
        future: _future,
        onRetry: () => setState(() {
          _future = _muat();
        }),
        builder: (o) {
          if (o.jadwal.isEmpty) {
            return const KartuKosong(
              icon: Icons.event_busy,
              judul: 'Belum ada jadwal',
              pesan: 'Petugas belum menambahkan jadwal penjemputan.',
            );
          }
          return Form(
            key: _form,
            child: ListView(
              physics: _geserPeta ? const NeverScrollableScrollPhysics() : null,
              padding: const EdgeInsets.all(16),
              children: [
                PilihanField<int>(
                  label: 'Jenis sampah',
                  value: _jenisId,
                  items: [
                    for (final j in o.jenis)
                      DropdownMenuItem(value: j.id, child: Text(j.nama)),
                  ],
                  onChanged: (v) => setState(() => _jenisId = v),
                ),
                const SizedBox(height: 12),
                PilihanField<int>(
                  label: 'Jadwal penjemputan',
                  value: _jadwalId,
                  items: [
                    for (final d in o.jadwal)
                      DropdownMenuItem(
                        value: d.id,
                        child: Text(
                          '${tgl(d.tanggal)} · ${d.jam}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _jadwalId = v),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _berat,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Perkiraan berat (kg, maks. 50)',
                  ),
                  validator: (v) {
                    final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                    if (n == null) return 'Isi angka berat';
                    if (n <= 0) return 'Berat harus lebih dari 0';
                    if (n > 50) return 'Maksimal 50 kg';
                    return null;
                  },
                ),
                const JudulBagian('Lokasi penjemputan'),
                OutlinedButton.icon(
                  onPressed: _ambilGps ? null : _lokasi,
                  icon: _ambilGps
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                  label: const Text('Ambil lokasi saya'),
                ),
                if (_lat != null) ...[
                  const SizedBox(height: 8),
                  Listener(
                    onPointerDown: (_) => setState(() => _geserPeta = true),
                    onPointerUp: (_) => setState(() => _geserPeta = false),
                    onPointerCancel: (_) => setState(() => _geserPeta = false),
                    child: PetaMini(
                      key: ValueKey(_gpsKe),
                      lat: _lat!,
                      lng: _lng!,
                      tinggi: 220,
                      onPilih: (t) => setState(() {
                        _lat = t.latitude;
                        _lng = t.longitude;
                      }),
                    ),
                  ),
                  const Text(
                    'Geser peta untuk memindahkan titik jemput',
                    style: TextStyle(color: Warna.mu, fontSize: 12),
                  ),
                  Text(
                    '${_lat!.toStringAsFixed(5)}, '
                    '${_lng!.toStringAsFixed(5)}',
                    style: const TextStyle(color: Warna.mu),
                  ),
                ],
                const JudulBagian('Foto sampah (1-3, dari kamera)'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < _foto.length; i++)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              File(_foto[i].path),
                              width: 96,
                              height: 96,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: InkWell(
                              onTap: () => setState(() => _foto.removeAt(i)),
                              child: const CircleAvatar(
                                radius: 12,
                                backgroundColor: Warna.red,
                                child: Icon(
                                  Icons.close,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (_foto.length < 3)
                      InkWell(
                        onTap: _ambilFoto,
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: Warna.lt,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.photo_camera,
                            color: Warna.dk,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _dipilah,
                  onChanged: (v) => setState(() => _dipilah = v ?? false),
                  title: const Text('Sampah sudah saya pilah'),
                  subtitle: GestureDetector(
                    onTap: () => _lihatKetentuan(o.jenis),
                    child: const Text(
                      'Lihat ketentuan pemilahan',
                      style: TextStyle(
                        color: Warna.gr,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _kirim ? null : _submit,
                  child: _kirim
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Kirim Setoran'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
