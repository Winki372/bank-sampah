import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../petugas/jadwal_page.dart';
import '../petugas/jenis_sampah_crud_page.dart';
import '../petugas/ringkasan_page.dart';
import '../petugas/setoran_petugas_page.dart';
import '../profil/profil_petugas_page.dart';

/// Kerangka petugas: 5 tab. Petugas Utama memakai kerangka yang sama,
/// bedanya hanya menu "Kelola Akun Petugas" di halaman Profil.
class PetugasShell extends StatefulWidget {
  final Profil profil;
  const PetugasShell({super.key, required this.profil});

  @override
  State<PetugasShell> createState() => _PetugasShellState();
}

class _PetugasShellState extends State<PetugasShell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final halaman = <Widget>[
      const JenisSampahCrudPage(),
      const JadwalPage(),
      const SetoranPetugasPage(),
      const RingkasanPage(),
      ProfilPetugasPage(profil: widget.profil),
    ];
    return Scaffold(
      body: halaman[_i],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (v) => setState(() => _i = v),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.recycling), label: 'Jenis'),
          NavigationDestination(
              icon: Icon(Icons.event), label: 'Jadwal'),
          NavigationDestination(
              icon: Icon(Icons.local_shipping), label: 'Setoran'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart), label: 'Ringkasan'),
          NavigationDestination(
              icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
