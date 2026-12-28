import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/repo.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';
import 'proses_pencairan_sheet.dart';
import 'setoran_aksi_page.dart';

/// P5 + P7: daftar setoran & pencairan semua nasabah.
class SetoranPetugasPage extends StatefulWidget {
  const SetoranPetugasPage({super.key});

  @override
  State<SetoranPetugasPage> createState() => _SetoranPetugasState();
}

class _SetoranPetugasState extends State<SetoranPetugasPage> {
  int _tab = 0; // 0 = setoran, 1 = pencairan
  String _status = 'semua';
  late Future<List<Setoran>> _fs;
  late Future<List<Pencairan>> _fp;

  @override
  void initState() {
    super.initState();
    _fs = Repo.setoranSemua();
    _fp = Repo.pencairanSemua();
  }

  void _muat() {
    setState(() {
      _fs = Repo.setoranSemua();
      _fp = Repo.pencairanSemua();
    });
  }

  Widget _daftarSetoran() {
    return AsyncBody<List<Setoran>>(
      future: _fs,
      onRetry: _muat,
      builder: (all) {
        final data = _status == 'semua'
            ? all
            : all.where((s) => s.status == _status).toList();
        if (data.isEmpty) {
          return const KartuKosong(
            icon: Icons.inbox,
            judul: 'Tidak ada setoran',
            pesan: 'Belum ada setoran dengan status ini.',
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
                        builder: (_) => SetoranAksiPage(setoran: s),
                      ),
                    );
                    _muat();
                  },
                  title: Text('${s.namaNasabah ?? '-'} · ${s.jenisNama}'),
                  subtitle: Text(
                      '${nomorNota(s.id, s.tanggal)} · '
                      '~${kg(s.beratEstimasi)}'),
                  trailing: ChipStatus(s.status),
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _ref(Pencairan p) =>
      p.noReferensi == null ? '' : '\nRef: ${p.noReferensi}';

  Widget _daftarPencairan() {
    return AsyncBody<List<Pencairan>>(
      future: _fp,
      onRetry: _muat,
      builder: (data) {
        if (data.isEmpty) {
          return const KartuKosong(
            icon: Icons.account_balance_wallet_outlined,
            judul: 'Belum ada pencairan',
            pesan: 'Pengajuan pencairan nasabah akan muncul di sini.',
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
                  onTap: p.status == 'diajukan'
                      ? () async {
                          final ok =
                              await showModalBottomSheet<bool>(
                            context: context,
                            isScrollControlled: true,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20)),
                            ),
                            builder: (c) =>
                                ProsesPencairanSheet(pencairan: p),
                          );
                          if (ok == true) _muat();
                        }
                      : null,
                  title: Text(
                      '${p.namaNasabah ?? '-'} · ${rupiah(p.jumlah)}'),
                  subtitle: Text(
                      '${p.penyedia} ${p.nomor} a.n. ${p.atasNama}'
                      '${_ref(p)}'),
                  isThreeLine: p.noReferensi != null,
                  trailing: ChipStatus(p.status),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setoran')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Setoran')),
                ButtonSegment(value: 1, label: Text('Pencairan')),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => setState(() => _tab = s.first),
            ),
          ),
          if (_tab == 0)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final k in
                      ['semua', 'diajukan', 'dijemput', 'selesai'])
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(k[0].toUpperCase() + k.substring(1)),
                        selected: _status == k,
                        onSelected: (_) => setState(() => _status = k),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: _tab == 0 ? _daftarSetoran() : _daftarPencairan(),
          ),
        ],
      ),
    );
  }
}
