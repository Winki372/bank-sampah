import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/repo.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';
import 'setoran_detail_page.dart';

/// N6 + N14: riwayat setoran milik nasabah (F3) dan empty state (T3).
class RiwayatSetoranPage extends StatefulWidget {
  const RiwayatSetoranPage({super.key});

  @override
  State<RiwayatSetoranPage> createState() => _RiwayatSetoranState();
}

class _RiwayatSetoranState extends State<RiwayatSetoranPage> {
  late Future<List<Setoran>> _future;

  @override
  void initState() {
    super.initState();
    _future = Repo.setoranSaya();
  }

  void _muat() => setState(() { _future = Repo.setoranSaya(); });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Setoran')),
      body: AsyncBody<List<Setoran>>(
        future: _future,
        onRetry: _muat,
        builder: (data) {
          if (data.isEmpty) {
            return const KartuKosong(
              icon: Icons.inbox,
              judul: 'Belum ada setoran',
              pesan: 'Ajukan setoran pertamamu lewat tab Ajukan.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _muat(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: data.length,
              itemBuilder: (c, i) {
                final s = data[i];
                return Card(
                  color: Colors.white,
                  child: ListTile(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SetoranDetailPage(setoran: s),
                        ),
                      );
                    },
                    title: Text(s.jenisNama),
                    subtitle: Text(
                      '${tgl(s.tanggal)} · ~${kg(s.beratEstimasi)}',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        ChipStatus(s.status),
                        if (s.totalNilai != null)
                          Text(
                            rupiah(s.totalNilai!),
                            style: const TextStyle(
                              color: Warna.dk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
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
