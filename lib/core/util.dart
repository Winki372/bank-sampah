import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme.dart';

/// Error buatan sendiri, pesannya langsung ditampilkan ke pengguna.
class AppError implements Exception {
  final String pesan;
  AppError(this.pesan);
  @override
  String toString() => pesan;
}

const _bln = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String rupiah(num n) {
  final s = n.round().toString();
  final t = s.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => '.',
  );
  return 'Rp $t';
}

String tgl(DateTime d) => '${d.day} ${_bln[d.month - 1]} ${d.year}';

String tglJam(DateTime d) {
  final l = d.toLocal();
  final j = l.hour.toString().padLeft(2, '0');
  final m = l.minute.toString().padLeft(2, '0');
  return '${tgl(l)}, $j.$m';
}

String kg(double v) {
  final bulat = v == v.roundToDouble();
  return '${v.toStringAsFixed(bulat ? 0 : 1)} kg';
}

String nomorNota(int id, DateTime d) {
  final y = d.toLocal().year;
  return 'NS-$y-${id.toString().padLeft(4, '0')}';
}

/// Mengubah error teknis menjadi kalimat yang ramah.
String pesanError(Object e) {
  if (e is AuthException) {
    final m = e.message.toLowerCase();
    if (m.contains('invalid login')) {
      return 'Email atau password salah.';
    }
    if (m.contains('already registered')) {
      return 'Email sudah terdaftar.';
    }
    if (m.contains('not confirmed')) {
      return 'Email belum dikonfirmasi. Matikan "Confirm email" '
          'di Supabase.';
    }
    return e.message;
  }
  if (e is PostgrestException) return e.message;
  if (e is StorageException) return e.message;
  if (e is SocketException || e is TimeoutException) {
    return 'Tidak ada koneksi internet. Coba lagi.';
  }
  return e.toString().replaceFirst('Exception: ', '');
}

void notif(BuildContext context, String pesan, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(pesan),
      backgroundColor: error ? Warna.red : Warna.dk,
    ),
  );
}

Future<bool> konfirmasi(
  BuildContext context,
  String judul,
  String isi,
) async {
  final ya = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(judul),
      content: Text(isi),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Ya'),
        ),
      ],
    ),
  );
  return ya ?? false;
}
