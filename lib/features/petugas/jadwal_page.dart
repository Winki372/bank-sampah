import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/db.dart';
import '../../core/models.dart';
import '../../core/repo.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

/// P4: CRUD master data jadwal penjemputan (F2).
class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalState();
}

class _JadwalState extends State<JadwalPage> {
  late Future<List<Jadwal>> _future;

  @override
  void initState() {
    super.initState();
    _future = Repo.jadwal();
  }

  void _muat() => setState(() => _future = Repo.jadwal());

  Future<void> _form([Jadwal? j]) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (c) => _FormJadwalSheet(jadwal: j),
    );
    if (ok == true) _muat();
  }

  Future<void> _hapus(Jadwal j) async {
    final ya = await konfirmasi(
        context, 'Hapus jadwal', '${tgl(j.tanggal)} · ${j.area}?');
    if (!ya) return;
    try {
      await db.from('jadwal').delete().eq('id', j.id);
      if (mounted) notif(context, 'Jadwal dihapus.');
      _muat();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      notif(
        context,
        e.code == '23503'
            ? 'Jadwal sudah dipakai setoran, tidak bisa dihapus.'
            : pesanError(e),
        error: true,
      );
    } catch (e) {
      if (mounted) notif(context, pesanError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Penjemputan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        backgroundColor: Warna.yl,
        foregroundColor: Warna.tx,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: AsyncBody<List<Jadwal>>(
        future: _future,
        onRetry: _muat,
        builder: (data) {
          if (data.isEmpty) {
            return const KartuKosong(
              icon: Icons.event_busy,
              judul: 'Belum ada jadwal',
              pesan: 'Tekan Tambah untuk membuat jadwal penjemputan.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _muat(),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              itemCount: data.length,
              itemBuilder: (c, i) {
                final j = data[i];
                return Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const Icon(Icons.event, color: Warna.dk),
                    title: Text('${tgl(j.tanggal)} · ${j.jam}'),
                    subtitle: Text(j.area),
                    onTap: () => _form(j),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Warna.red),
                      onPressed: () => _hapus(j),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _FormJadwalSheet extends StatefulWidget {
  final Jadwal? jadwal;
  const _FormJadwalSheet({this.jadwal});

  @override
  State<_FormJadwalSheet> createState() => _FormJadwalState();
}

class _FormJadwalState extends State<_FormJadwalSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _jam;
  late final TextEditingController _area;
  DateTime? _tanggal;
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    _jam = TextEditingController(text: widget.jadwal?.jam ?? '');
    _area = TextEditingController(text: widget.jadwal?.area ?? '');
    _tanggal = widget.jadwal?.tanggal;
  }

  @override
  void dispose() {
    _jam.dispose();
    _area.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (d != null) setState(() => _tanggal = d);
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    if (_tanggal == null) {
      notif(context, 'Pilih tanggal dahulu.', error: true);
      return;
    }
    setState(() => _sibuk = true);
    final t = _tanggal!;
    final data = {
      'tanggal': '${t.year}-${t.month.toString().padLeft(2, '0')}-'
          '${t.day.toString().padLeft(2, '0')}',
      'jam': _jam.text.trim(),
      'area': _area.text.trim(),
    };
    try {
      if (widget.jadwal == null) {
        await db.from('jadwal').insert(data);
      } else {
        await db
            .from('jadwal')
            .update(data)
            .eq('id', widget.jadwal!.id);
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
        judul: widget.jadwal == null ? 'Tambah Jadwal' : 'Ubah Jadwal',
        labelAksi: 'Simpan',
        sibuk: _sibuk,
        onAksi: _simpan,
        isi: [
          OutlinedButton.icon(
            onPressed: _pilihTanggal,
            icon: const Icon(Icons.calendar_today),
            label: Text(_tanggal == null
                ? 'Pilih tanggal'
                : tgl(_tanggal!)),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _jam,
            decoration: const InputDecoration(
                labelText: 'Jam (mis. 08.00 - 10.00)'),
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Jam wajib diisi' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _area,
            decoration: const InputDecoration(labelText: 'Area'),
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Area wajib diisi' : null,
          ),
        ],
      ),
    );
  }
}
