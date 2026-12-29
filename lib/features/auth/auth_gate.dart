import 'package:flutter/material.dart';

import '../../core/db.dart';
import '../../core/models.dart';
import '../../core/repo.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';
import '../shell/nasabah_shell.dart';
import '../shell/petugas_shell.dart';
import 'login_page.dart';

/// Pintu masuk aplikasi (T4: sesi tetap tersimpan).
/// Belum login -> LoginPage. Sudah login -> shell sesuai role.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<Profil?> _future;

  @override
  void initState() {
    super.initState();
    _future = _muat();
  }

  Future<Profil?> _muat() async {
    if (db.auth.currentUser == null) return null;
    return Repo.profilSaya();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Profil?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.hasError) {
          return Scaffold(
            body: ErrorRetry(
              pesan: pesanError(snap.error!),
              onRetry: () => setState(() { _future = _muat(); }),
            ),
          );
        }
        final p = snap.data;
        if (p == null) return const LoginPage();
        return p.petugas
            ? PetugasShell(profil: p)
            : NasabahShell(profil: p);
      },
    );
  }
}

/// Keluar dari akun lalu kembali ke gerbang.
Future<void> keluar(BuildContext context) async {
  final ya = await konfirmasi(
      context, 'Keluar', 'Yakin ingin keluar dari akun ini?');
  if (!ya) return;
  await db.auth.signOut();
  if (!context.mounted) return;
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const AuthGate()),
    (route) => false,
  );
}
