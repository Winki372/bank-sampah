import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../auth/auth_gate.dart';
import 'kelola_akun_page.dart';
import 'panduan_page.dart';

/// P10 / P11: profil petugas. Menu Kelola Akun hanya untuk Petugas Utama.
class ProfilPetugasPage extends StatelessWidget {
  final Profil profil;
  const ProfilPetugasPage({super.key, required this.profil});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profil.nama,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Chip(
                    label: Text(profil.labelRole),
                    backgroundColor: profil.utama ? Warna.yl : Warna.pale,
                  ),
                  BarisInfo('Email', profil.email),
                  BarisInfo('No. HP', profil.noHp ?? '-'),
                ],
              ),
            ),
          ),
          Card(
            color: Colors.white,
            child: Column(
              children: [
                if (profil.utama)
                  ListTile(
                    leading: const Icon(Icons.manage_accounts),
                    title: const Text('Kelola Akun Petugas'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const KelolaAkunPage(),
                      ),
                    ),
                  ),
                ListTile(
                  leading: const Icon(Icons.menu_book),
                  title: const Text('Panduan'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PanduanPage(petugas: true),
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
    );
  }
}
