import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config.dart';
import '../../core/db.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

/// P12: khusus Petugas Utama. Tambah / cabut akun petugas.
class KelolaAkunPage extends StatefulWidget {
  const KelolaAkunPage({super.key});

  @override
  State<KelolaAkunPage> createState() => _KelolaAkunState();
}

class _KelolaAkunState extends State<KelolaAkunPage> {
  late Future<List<Profil>> _future;

  @override
  void initState() {
    super.initState();
    _future = _muat();
  }

  Future<List<Profil>> _muat() async {
    final r = await db
        .from('profiles')
        .select()
        .neq('role', 'nasabah')
        .order('nama');
    return r.map((e) => Profil.fromJson(e)).toList();
  }

  void _segarkan() => setState(() { _future = _muat(); });

  Future<void> _tambah() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (c) => const _TambahPetugasSheet(),
    );
    if (ok == true) _segarkan();
  }

  Future<void> _cabut(Profil p) async {
    final ya = await konfirmasi(context, 'Cabut peran petugas',
        '${p.nama} akan kembali menjadi nasabah.');
    if (!ya) return;
    try {
      await db.rpc('cabut_petugas', params: {'p_user': p.id});
      if (mounted) notif(context, 'Peran petugas dicabut.');
      _segarkan();
    } catch (e) {
      if (mounted) notif(context, pesanError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Akun Petugas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambah,
        backgroundColor: Warna.yl,
        foregroundColor: Warna.tx,
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah Petugas'),
      ),
      body: AsyncBody<List<Profil>>(
        future: _future,
        onRetry: _segarkan,
        builder: (data) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: data.length,
          itemBuilder: (c, i) {
            final p = data[i];
            return Card(
              color: Colors.white,
              child: ListTile(
                title: Text(p.nama),
                subtitle: Text('${p.email}\n${p.labelRole}'),
                isThreeLine: true,
                trailing: p.utama
                    ? null
                    : TextButton(
                        onPressed: () => _cabut(p),
                        child: const Text('Cabut',
                            style: TextStyle(color: Warna.red)),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TambahPetugasSheet extends StatefulWidget {
  const _TambahPetugasSheet();

  @override
  State<_TambahPetugasSheet> createState() => _TambahPetugasState();
}

class _TambahPetugasState extends State<_TambahPetugasSheet> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _sibuk = false;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  /// Membuat akun lewat klien kedua supaya sesi Petugas Utama
  /// tidak ikut berganti, lalu menaikkan perannya via RPC.
  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sibuk = true);
    final temp = SupabaseClient(
      Config.url,
      Config.key,
        authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    try {
      final res = await temp.auth.signUp(
        email: _email.text.trim(),
        password: _pass.text,
        data: {'nama': _nama.text.trim()},
      );
      final id = res.user?.id;
      if (id == null) throw AppError('Akun gagal dibuat.');
      await db.rpc('jadikan_petugas', params: {'p_user': id});
      if (!mounted) return;
      notif(context, 'Petugas ditambahkan.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _sibuk = false);
        notif(context, pesanError(e), error: true);
      }
    } finally {
      await temp.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: KerangkaSheet(
        judul: 'Tambah Petugas',
        labelAksi: 'Simpan',
        sibuk: _sibuk,
        onAksi: _simpan,
        isi: [
          TextFormField(
            controller: _nama,
            decoration: const InputDecoration(labelText: 'Nama'),
            validator: (v) => (v ?? '').trim().length < 3
                ? 'Nama minimal 3 huruf'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
            validator: (v) {
              final t = (v ?? '').trim();
              return (t.contains('@') && t.contains('.'))
                  ? null
                  : 'Email tidak valid';
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _pass,
            decoration: const InputDecoration(
                labelText: 'Password sementara (min. 6)'),
            validator: (v) =>
                (v ?? '').length < 6 ? 'Minimal 6 karakter' : null,
          ),
        ],
      ),
    );
  }
}
