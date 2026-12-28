import 'package:flutter/material.dart';

import '../../core/db.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

/// P8: petugas mengisi nomor referensi setelah transfer manual.
class ProsesPencairanSheet extends StatefulWidget {
  final Pencairan pencairan;
  const ProsesPencairanSheet({super.key, required this.pencairan});

  @override
  State<ProsesPencairanSheet> createState() => _ProsesPencairanState();
}

class _ProsesPencairanState extends State<ProsesPencairanSheet> {
  final _form = GlobalKey<FormState>();
  final _ref = TextEditingController();
  bool _sibuk = false;

  @override
  void dispose() {
    _ref.dispose();
    super.dispose();
  }

  Future<void> _selesai() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sibuk = true);
    try {
      await db.rpc(
        'proses_pencairan',
        params: {'p_id': widget.pencairan.id, 'p_ref': _ref.text.trim()},
      );
      if (!mounted) return;
      notif(context, 'Pencairan ditandai selesai.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _sibuk = false);
        notif(context, pesanError(e), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pencairan;
    return Form(
      key: _form,
      child: KerangkaSheet(
        judul: 'Proses Pencairan',
        labelAksi: 'Tandai Selesai',
        sibuk: _sibuk,
        onAksi: _selesai,
        isi: [
          Text(
            rupiah(p.jumlah),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Warna.dk,
            ),
          ),
          const SizedBox(height: 8),
          BarisInfo('Nasabah', p.namaNasabah ?? '-'),
          BarisInfo('Tujuan', p.penyedia),
          BarisInfo('Nomor', p.nomor),
          BarisInfo('Atas nama', p.atasNama),
          const SizedBox(height: 8),
          const Text(
            'Transfer dahulu di luar aplikasi, lalu isi nomor '
            'referensi dari bukti transfer.',
            style: TextStyle(color: Warna.mu),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _ref,
            decoration: const InputDecoration(
              labelText: 'No. referensi / ID transaksi',
            ),
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Nomor referensi wajib diisi' : null,
          ),
        ],
      ),
    );
  }
}
