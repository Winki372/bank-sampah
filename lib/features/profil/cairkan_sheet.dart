import 'package:flutter/material.dart';

import '../../core/db.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

/// N10: ajukan pencairan. Aturan final dicek ulang oleh database.
class CairkanSheet extends StatefulWidget {
  final int saldo;
  final Akun? akun;
  const CairkanSheet({super.key, required this.saldo, required this.akun});

  @override
  State<CairkanSheet> createState() => _CairkanSheetState();
}

class _CairkanSheetState extends State<CairkanSheet> {
  final _form = GlobalKey<FormState>();
  final _jumlah = TextEditingController();
  bool _sibuk = false;

  @override
  void dispose() {
    _jumlah.dispose();
    super.dispose();
  }

  Future<void> _ajukan() async {
    if (widget.akun == null) {
      notif(context, 'Isi rekening di Profil dahulu.', error: true);
      return;
    }
    if (!_form.currentState!.validate()) return;
    setState(() => _sibuk = true);
    try {
      await db.rpc('ajukan_pencairan',
          params: {'p_jumlah': int.parse(_jumlah.text.trim())});
      if (!mounted) return;
      notif(context, 'Pencairan diajukan.');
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
    final a = widget.akun;
    return Form(
      key: _form,
      child: KerangkaSheet(
        judul: 'Cairkan Saldo',
        labelAksi: 'Ajukan',
        sibuk: _sibuk,
        onAksi: _ajukan,
        isi: [
          Text('Saldo: ${rupiah(widget.saldo)}',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(
            a == null
                ? 'Belum ada rekening tujuan.'
                : 'Tujuan: ${a.penyedia} ${a.nomor} (${a.atasNama})',
            style: const TextStyle(color: Warna.mu),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _jumlah,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Jumlah (Rp)',
              helperText: 'Minimal Rp 10.000',
            ),
            validator: (v) {
              final n = int.tryParse((v ?? '').trim());
              if (n == null) return 'Isi angka tanpa titik';
              if (n < 10000) return 'Minimal Rp 10.000';
              if (n > widget.saldo) return 'Melebihi saldo';
              return null;
            },
          ),
        ],
      ),
    );
  }
}
