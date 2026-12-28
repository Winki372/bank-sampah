import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../nasabah/ajukan_setoran_page.dart';
import '../nasabah/jenis_sampah_list_page.dart';
import '../nasabah/riwayat_setoran_page.dart';
import '../profil/profil_nasabah_page.dart';

/// Kerangka nasabah: 4 tab dengan NavigationBar (Minggu 6).
class NasabahShell extends StatefulWidget {
  final Profil profil;
  const NasabahShell({super.key, required this.profil});

  @override
  State<NasabahShell> createState() => _NasabahShellState();
}

class _NasabahShellState extends State<NasabahShell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final halaman = <Widget>[
      const JenisSampahListPage(),
      AjukanSetoranPage(onBerhasil: () => setState(() => _i = 2)),
      const RiwayatSetoranPage(),
      ProfilNasabahPage(profil: widget.profil),
    ];
    return Scaffold(
      body: halaman[_i],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (v) => setState(() => _i = v),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.recycling), label: 'Jenis Sampah'),
          NavigationDestination(
              icon: Icon(Icons.add_circle_outline), label: 'Ajukan'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long), label: 'Setoran'),
          NavigationDestination(
              icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
