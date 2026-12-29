import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/repo.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

/// N12: riwayat pencairan milik nasabah (F3).
class RiwayatPencairanPage extends StatefulWidget {
  const RiwayatPencairanPage({super.key});

  @override
  State<RiwayatPencairanPage> createState() => _RiwayatPencairanState();
}

class _RiwayatPencairanState extends State<RiwayatPencairanPage> {
  late Future<List<Pencairan>> _future;

  @override
  void initState() {
    super.initState();
    _future = Repo.pencairanSaya();
  }

  void _muat() => setState(() { _future = Repo.pencairanSaya(); });

  String _rincian(Pencairan p) {
    final ref = p.noReferensi == null ? '' : '\nRef: ${p.noReferensi}';
    return '${tglJam(p.tanggal)}\n${p.penyedia} ${p.nomor}$ref';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pencairan')),
      body: AsyncBody<List<Pencairan>>(
        future: _future,
        onRetry: _muat,
        builder: (data) {
          if (data.isEmpty) {
            return const KartuKosong(
              icon: Icons.account_balance_wallet_outlined,
              judul: 'Belum ada pencairan',
              pesan: 'Pencairan yang kamu ajukan akan tampil di sini.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _muat(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: data.length,
              itemBuilder: (c, i) {
                final p = data[i];
                return Card(
                  color: Colors.white,
                  child: ListTile(
                    title: Text(rupiah(p.jumlah),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Warna.dk)),
                    subtitle: Text(_rincian(p)),
                    isThreeLine: true,
                    trailing: ChipStatus(p.status),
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
