import 'package:flutter/material.dart';

import '../../core/db.dart';
import '../../core/models.dart';
import '../../core/repo.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';
import '../auth/auth_gate.dart';
import 'cairkan_sheet.dart';
import 'data_diri_sheet.dart';
import 'panduan_page.dart';
import 'rekening_sheet.dart';
import 'riwayat_pencairan_page.dart';

class _Data {
  final Profil profil;
  final int saldo;
  final Akun? akun;
  _Data(this.profil, this.saldo, this.akun);
}

/// N9: profil nasabah = data diri + saldo + rekening + menu.
class ProfilNasabahPage extends StatefulWidget {
  final Profil profil;
  const ProfilNasabahPage({super.key, required this.profil});

  @override
  State<ProfilNasabahPage> createState() => _ProfilNasabahState();
}

class _ProfilNasabahState extends State<ProfilNasabahPage> {
  late Future<_Data> _future;

  @override
  void initState() {
    super.initState();
    _future = _muat();
  }

  Future<_Data> _muat() async {
    final p = await Repo.profilSaya();
    final s = await Repo.saldo();
    final r = await db
        .from('akun_pencairan')
        .select()
        .eq('user_id', p.id)
        .maybeSingle();
    return _Data(p, s, r == null ? null : Akun.fromJson(r));
  }

  void _segarkan() => setState(() { _future = _muat(); });

  Future<void> _sheet(Widget w) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (c) => w,
    );
    if (ok == true) _segarkan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: AsyncBody<_Data>(
        future: _future,
        onRetry: _segarkan,
        builder: (d) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.profil.nama,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    BarisInfo('Email', d.profil.email),
                    BarisInfo('No. HP', d.profil.noHp ?? '-'),
                    BarisInfo('Alamat', d.profil.alamat ?? '-'),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () =>
                            _sheet(DataDiriSheet(profil: d.profil)),
                        child: const Text('Ubah data diri'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Card(
              color: Warna.dk,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Saldo kamu',
                        style: TextStyle(color: Colors.white70)),
                    Text(rupiah(d.saldo),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Warna.yl,
                        foregroundColor: Warna.tx,
                      ),
                      onPressed: () => _sheet(
                          CairkanSheet(saldo: d.saldo, akun: d.akun)),
                      child: const Text('Cairkan Saldo'),
                    ),
                  ],
                ),
              ),
            ),
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.account_balance_wallet),
                title: Text(d.akun == null
                    ? 'Belum ada rekening'
                    : '${d.akun!.penyedia} · ${d.akun!.nomor}'),
                subtitle: Text(d.akun?.atasNama ??
                    'Isi dulu untuk bisa mencairkan saldo'),
                trailing: TextButton(
                  onPressed: () => _sheet(RekeningSheet(akun: d.akun)),
                  child: Text(d.akun == null ? 'Isi' : 'Ubah'),
                ),
              ),
            ),
            Card(
              color: Colors.white,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.history),
                    title: const Text('Riwayat Pencairan'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RiwayatPencairanPage(),
                        ),
                      );
                      _segarkan();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.menu_book),
                    title: const Text('Panduan'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PanduanPage(petugas: false),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Warna.red),
                    title: const Text('Keluar',
                        style: TextStyle(color: Warna.red)),
                    onTap: () => keluar(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
