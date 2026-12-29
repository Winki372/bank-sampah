import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/db.dart';
import '../../core/lokasi.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';
import '../nasabah/setoran_detail_page.dart';

/// P6: detail setoran untuk petugas + aksi dijemput / selesai.
class SetoranAksiPage extends StatefulWidget {
  final Setoran setoran;
  const SetoranAksiPage({super.key, required this.setoran});

  @override
  State<SetoranAksiPage> createState() => _SetoranAksiState();
}

class _SetoranAksiState extends State<SetoranAksiPage> {
  late Setoran _s;
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    _s = widget.setoran;
  }

  Future<void> _muatUlang() async {
    final r = await db
        .from('setoran')
        .select(
          '*, jenis_sampah(nama), jadwal(tanggal,jam,area), '
          'nasabah:profiles!user_id(nama,no_hp,alamat)',
        )
        .eq('id', _s.id)
        .single();
    setState(() => _s = Setoran.fromJson(r));
  }

  Future<void> _dijemput() async {
    setState(() => _sibuk = true);
    try {
      final p = await ambilLokasi();
      final jarak = Geolocator.distanceBetween(
        _s.lat,
        _s.lng,
        p.latitude,
        p.longitude,
      );
      if (jarak > 100) {
        throw AppError(
          'Anda ${jarak.round()} m dari titik jemput (maks. 100 m). '
          'Dekati lokasi nasabah.',
        );
      }
      await db.rpc(
        'tandai_dijemput',
        params: {'p_id': _s.id, 'p_lat': p.latitude, 'p_lng': p.longitude},
      );
      await _muatUlang();
      if (mounted) notif(context, 'Ditandai dijemput.');
    } catch (e) {
      if (mounted) notif(context, pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _selesaikan() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (c) => _SelesaikanSheet(setoran: _s),
    );
    if (ok == true) {
      await _muatUlang();
      if (mounted) notif(context, 'Setoran selesai. Saldo bertambah.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    return Scaffold(
      appBar: AppBar(title: Text(nomorNota(s.id, s.tanggal))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                s.namaNasabah ?? '-',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              ChipStatus(s.status),
            ],
          ),
          BarisInfo('No. HP', s.hpNasabah ?? '-'),
          BarisInfo('Alamat', s.alamatNasabah ?? '-'),
          BarisInfo('Jenis', s.jenisNama),
          BarisInfo('Estimasi', kg(s.beratEstimasi)),
          if (s.jadwal != null)
            BarisInfo('Jadwal', '${tgl(s.jadwal!.tanggal)}, ${s.jadwal!.jam}'),
          if (s.beratAktual != null)
            BarisInfo('Berat aktual', kg(s.beratAktual!)),
          if (s.totalNilai != null) BarisInfo('Total', rupiah(s.totalNilai!)),
          if (s.catatan != null) BarisInfo('Catatan', s.catatan!),
          const JudulBagian('Titik jemput'),
          PetaMini(lat: s.lat, lng: s.lng, posisiSaya: true),
          const SizedBox(height: 20),
          if (s.status == 'diajukan')
            FilledButton.icon(
              onPressed: _sibuk ? null : _dijemput,
              icon: _sibuk
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.my_location),
              label: const Text('Tandai dijemput'),
            ),
          if (s.status == 'dijemput')
            FilledButton(
              onPressed: _selesaikan,
              child: const Text('Selesaikan Setoran'),
            ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SetoranDetailPage(setoran: s)),
            ),
            child: const Text('Lihat foto setoran'),
          ),
        ],
      ),
    );
  }
}

class _SelesaikanSheet extends StatefulWidget {
  final Setoran setoran;
  const _SelesaikanSheet({required this.setoran});

  @override
  State<_SelesaikanSheet> createState() => _SelesaikanState();
}

class _SelesaikanState extends State<_SelesaikanSheet> {
  final _form = GlobalKey<FormState>();
  final _berat = TextEditingController();
  final _catatan = TextEditingController();
  bool _sibuk = false;

  @override
  void dispose() {
    _berat.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sibuk = true);
    try {
      await db.rpc(
        'selesaikan_setoran',
        params: {
          'p_id': widget.setoran.id,
          'p_berat': double.parse(_berat.text.replaceAll(',', '.')),
          'p_catatan': _catatan.text.trim(),
        },
      );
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
    final est = widget.setoran.beratEstimasi;
    return Form(
      key: _form,
      child: KerangkaSheet(
        judul: 'Selesaikan Setoran',
        labelAksi: 'Selesai',
        sibuk: _sibuk,
        onAksi: _simpan,
        isi: [
          Text(
            'Estimasi nasabah: ${kg(est)}',
            style: const TextStyle(color: Warna.mu),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _berat,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Berat aktual hasil timbang (kg)',
            ),
            validator: (v) {
              final n = double.tryParse((v ?? '').replaceAll(',', '.'));
              if (n == null) return 'Isi angka berat';
              if (n < 0 || n > 50) return 'Berat 0 - 50 kg';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _catatan,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Catatan',
              helperText: 'Wajib bila berat 0 atau jauh dari estimasi',
            ),
            validator: (v) {
              final n = double.tryParse(_berat.text.replaceAll(',', '.'));
              if (n == null) return null;
              final jauh = (n - est).abs() > est * 0.5;
              if ((n == 0 || jauh) && (v ?? '').trim().isEmpty) {
                return 'Catatan wajib diisi';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}
