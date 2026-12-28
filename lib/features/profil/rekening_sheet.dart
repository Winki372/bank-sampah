import 'package:flutter/material.dart';

import '../../core/db.dart';
import '../../core/models.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

const _ewallet = ['DANA', 'OVO', 'GoPay', 'ShopeePay'];
const _bank = ['BCA', 'BRI', 'BNI', 'Mandiri', 'BSI'];

/// N11: isi / ubah rekening atau e-wallet tujuan pencairan.
class RekeningSheet extends StatefulWidget {
  final Akun? akun;
  const RekeningSheet({super.key, this.akun});

  @override
  State<RekeningSheet> createState() => _RekeningSheetState();
}

class _RekeningSheetState extends State<RekeningSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nomor;
  late final TextEditingController _nama;
  late String _jenis;
  String? _penyedia;
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    _jenis = widget.akun?.jenis ?? 'ewallet';
    _penyedia = widget.akun?.penyedia;
    _nomor = TextEditingController(text: widget.akun?.nomor ?? '');
    _nama = TextEditingController(text: widget.akun?.atasNama ?? '');
  }

  @override
  void dispose() {
    _nomor.dispose();
    _nama.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    if (_penyedia == null) {
      notif(context, 'Pilih penyedia dahulu.', error: true);
      return;
    }
    setState(() => _sibuk = true);
    try {
      await db.from('akun_pencairan').upsert({
        'user_id': db.auth.currentUser!.id,
        'jenis': _jenis,
        'penyedia': _penyedia,
        'nomor': _nomor.text.trim(),
        'atas_nama': _nama.text.trim(),
      }, onConflict: 'user_id');
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _sibuk = false);
        notif(context, pesanError(e), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final daftar = _jenis == 'ewallet' ? _ewallet : _bank;
    return Form(
      key: _form,
      child: KerangkaSheet(
        judul: 'Rekening Pencairan',
        labelAksi: 'Simpan',
        sibuk: _sibuk,
        onAksi: _simpan,
        isi: [
          Row(
            children: [
              ChoiceChip(
                label: const Text('E-wallet'),
                selected: _jenis == 'ewallet',
                onSelected: (_) => setState(() {
                  _jenis = 'ewallet';
                  _penyedia = null;
                }),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Bank'),
                selected: _jenis == 'bank',
                onSelected: (_) => setState(() {
                  _jenis = 'bank';
                  _penyedia = null;
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PilihanField<String>(
            label: 'Penyedia',
            value: _penyedia,
            items: [
              for (final p in daftar)
                DropdownMenuItem(value: p, child: Text(p)),
            ],
            onChanged: (v) => setState(() => _penyedia = v),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _nomor,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'Nomor rekening / HP e-wallet'),
            validator: (v) {
              final t = (v ?? '').trim();
              if (t.isEmpty) return 'Nomor wajib diisi';
              if (!RegExp(r'^\d{6,20}$').hasMatch(t)) {
                return 'Hanya angka, 6-20 digit';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _nama,
            decoration: const InputDecoration(labelText: 'Atas nama'),
            validator: (v) => (v ?? '').trim().isEmpty
                ? 'Nama pemilik wajib diisi'
                : null,
          ),
        ],
      ),
    );
  }
}
