import 'package:flutter/material.dart';

/// N13 / P13: panduan penggunaan. Isi berbeda untuk nasabah & petugas.
class PanduanPage extends StatelessWidget {
  final bool petugas;
  const PanduanPage({super.key, required this.petugas});

  @override
  Widget build(BuildContext context) {
    final isi = petugas ? _petugas : _nasabah;
    return Scaffold(
      appBar: AppBar(title: const Text('Panduan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final e in isi)
            Card(
              color: Colors.white,
              child: ExpansionTile(
                title: Text(e[0]),
                childrenPadding: const EdgeInsets.all(16),
                expandedAlignment: Alignment.centerLeft,
                children: [Text(e[1])],
              ),
            ),
        ],
      ),
    );
  }
}

const _nasabah = [
  [
    'Cara menyetor sampah',
    '1. Buka tab Ajukan.\n2. Pilih jenis sampah dan jadwal.\n'
        '3. Isi perkiraan berat, ambil lokasi, dan foto sampah.\n'
        '4. Centang sudah dipilah, lalu Kirim Setoran.\n'
        '5. Petugas datang sesuai jadwal dan menimbang di tempat.'
  ],
  [
    'Cara mencairkan saldo',
    'Isi rekening / e-wallet di Profil. Tekan Cairkan Saldo, isi '
        'jumlah (minimal Rp 10.000). Petugas akan mentransfer dan '
        'mengisi nomor referensi transfer.'
  ],
  [
    'Arti status setoran',
    'Diajukan: menunggu dijemput.\nDijemput: petugas sudah di lokasi.\n'
        'Selesai: sampah ditimbang, nilai masuk saldo.'
  ],
];

const _petugas = [
  [
    'Menjemput setoran',
    'Buka tab Setoran, pilih setoran berstatus Diajukan. Datangi '
        'lokasi, lalu tekan Tandai dijemput. Anda harus berada dalam '
        '100 meter dari titik jemput.'
  ],
  [
    'Menyelesaikan setoran',
    'Timbang sampah di depan nasabah, tekan Selesaikan Setoran, '
        'isi berat aktual. Catatan wajib bila berat 0 atau jauh dari '
        'estimasi.'
  ],
  [
    'Memproses pencairan',
    'Transfer ke rekening nasabah di luar aplikasi. Lalu buka '
        'pencairan tersebut, isi nomor referensi / ID transaksi dari '
        'bukti transfer, dan tandai selesai.'
  ],
];
