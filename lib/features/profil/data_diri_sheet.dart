import 'package:flutter/material.dart';

import '../../core/db.dart';
import '../../core/models.dart';
import '../../core/util.dart';
import '../../core/widgets.dart';

/// Ubah nama, no. HP, dan alamat (kolom lain dikunci oleh database).
class DataDiriSheet extends StatefulWidget {
  final Profil profil;
  const DataDiriSheet({super.key, required this.profil});

  @override
  State<DataDiriSheet> createState() => _DataDiriSheetState();
}

class _DataDiriSheetState extends State<DataDiriSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _hp;
  late final TextEditingController _alamat;
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.profil.nama);
    _hp = TextEditingController(text: widget.profil.noHp ?? '');
    _alamat = TextEditingController(text: widget.profil.alamat ?? '');
  }

  @override
  void dispose() {
    _nama.dispose();
    _hp.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sibuk = true);
    try {
      await db.from('profiles').update({
        'nama': _nama.text.trim(),
        'no_hp': _hp.text.trim(),
        'alamat': _alamat.text.trim(),
      }).eq('id', widget.profil.id);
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
    return Form(
      key: _form,
      child: KerangkaSheet(
        judul: 'Ubah Data Diri',
        labelAksi: 'Simpan',
        sibuk: _sibuk,
        onAksi: _simpan,
        isi: [
          TextFormField(
            controller: _nama,
            decoration: const InputDecoration(labelText: 'Nama'),
            validator: (v) => (v ?? '').trim().length < 3
                ? 'Nama minimal 3 huruf'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _hp,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'No. HP'),
            validator: (v) {
              final t = (v ?? '').trim();
              if (t.isEmpty) return null;
              return RegExp(r'^\d{9,15}$').hasMatch(t)
                  ? null
                  : 'No. HP 9-15 digit angka';
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _alamat,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Alamat'),
          ),
        ],
      ),
    );
  }
}
