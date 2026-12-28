class Profil {
  final String id, nama, email, role;
  final String? noHp, alamat;

  Profil({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
    this.noHp,
    this.alamat,
  });

  factory Profil.fromJson(Map<String, dynamic> j) => Profil(
        id: j['id'] as String,
        nama: j['nama'] as String,
        email: j['email'] as String,
        role: j['role'] as String,
        noHp: j['no_hp'] as String?,
        alamat: j['alamat'] as String?,
      );

  bool get petugas => role != 'nasabah';
  bool get utama => role == 'petugas_utama';
  String get labelRole => role == 'petugas_utama'
      ? 'Petugas Utama'
      : (role == 'petugas' ? 'Petugas' : 'Nasabah');
}

class Kategori {
  final int id;
  final String nama, kelompok, ketentuan;

  Kategori({
    required this.id,
    required this.nama,
    required this.kelompok,
    required this.ketentuan,
  });

  factory Kategori.fromJson(Map<String, dynamic> j) => Kategori(
        id: j['id'] as int,
        nama: j['nama'] as String,
        kelompok: j['kelompok'] as String,
        ketentuan: j['ketentuan'] as String,
      );
}

class JenisSampah {
  final int id, kategoriId, harga;
  final String nama, deskripsi, kategori, kelompok, ketentuan;

  JenisSampah({
    required this.id,
    required this.kategoriId,
    required this.harga,
    required this.nama,
    required this.deskripsi,
    required this.kategori,
    required this.kelompok,
    required this.ketentuan,
  });

  factory JenisSampah.fromJson(Map<String, dynamic> j) {
    final k = (j['kategori'] ?? <String, dynamic>{})
        as Map<String, dynamic>;
    return JenisSampah(
      id: j['id'] as int,
      kategoriId: j['kategori_id'] as int,
      harga: j['harga_per_kg'] as int,
      nama: j['nama'] as String,
      deskripsi: (j['deskripsi'] ?? '') as String,
      kategori: (k['nama'] ?? '') as String,
      kelompok: (k['kelompok'] ?? 'kering') as String,
      ketentuan: (k['ketentuan'] ?? '') as String,
    );
  }
}

class Jadwal {
  final int id;
  final DateTime tanggal;
  final String jam, area;

  Jadwal({
    required this.id,
    required this.tanggal,
    required this.jam,
    required this.area,
  });

  factory Jadwal.fromJson(Map<String, dynamic> j) => Jadwal(
        id: j['id'] as int,
        tanggal: DateTime.parse(j['tanggal'] as String),
        jam: j['jam'] as String,
        area: j['area'] as String,
      );
}

class Setoran {
  final int id, jenisSampahId, jadwalId;
  final String userId, status, jenisNama;
  final DateTime tanggal;
  final double beratEstimasi, lat, lng;
  final double? beratAktual, latPetugas, lngPetugas;
  final String? catatan, namaNasabah, hpNasabah, alamatNasabah;
  final int? hargaPerKg, totalNilai;
  final Jadwal? jadwal;

  Setoran({
    required this.id,
    required this.jenisSampahId,
    required this.jadwalId,
    required this.userId,
    required this.status,
    required this.jenisNama,
    required this.tanggal,
    required this.beratEstimasi,
    required this.lat,
    required this.lng,
    this.beratAktual,
    this.latPetugas,
    this.lngPetugas,
    this.catatan,
    this.namaNasabah,
    this.hpNasabah,
    this.alamatNasabah,
    this.hargaPerKg,
    this.totalNilai,
    this.jadwal,
  });

  factory Setoran.fromJson(Map<String, dynamic> j) {
    final js = (j['jenis_sampah'] ?? <String, dynamic>{})
        as Map<String, dynamic>;
    final jd = j['jadwal'] as Map<String, dynamic>?;
    final n = j['nasabah'] as Map<String, dynamic>?;
    double? d(String k) => (j[k] as num?)?.toDouble();
    return Setoran(
      id: j['id'] as int,
      jenisSampahId: j['jenis_sampah_id'] as int,
      jadwalId: j['jadwal_id'] as int,
      userId: j['user_id'] as String,
      status: j['status'] as String,
      jenisNama: (js['nama'] ?? '-') as String,
      tanggal: DateTime.parse(j['tanggal'] as String),
      beratEstimasi: d('berat_estimasi') ?? 0,
      lat: d('lat') ?? 0,
      lng: d('lng') ?? 0,
      beratAktual: d('berat_aktual'),
      latPetugas: d('lat_petugas'),
      lngPetugas: d('lng_petugas'),
      catatan: j['catatan_petugas'] as String?,
      namaNasabah: n?['nama'] as String?,
      hpNasabah: n?['no_hp'] as String?,
      alamatNasabah: n?['alamat'] as String?,
      hargaPerKg: j['harga_per_kg'] as int?,
      totalNilai: j['total_nilai'] as int?,
      jadwal: jd == null ? null : Jadwal.fromJson({'id': 0, ...jd}),
    );
  }
}

class Pencairan {
  final int id, jumlah;
  final String userId, penyedia, nomor, atasNama, status;
  final String? noReferensi, namaNasabah;
  final DateTime tanggal;

  Pencairan({
    required this.id,
    required this.jumlah,
    required this.userId,
    required this.penyedia,
    required this.nomor,
    required this.atasNama,
    required this.status,
    required this.tanggal,
    this.noReferensi,
    this.namaNasabah,
  });

  factory Pencairan.fromJson(Map<String, dynamic> j) {
    final n = j['nasabah'] as Map<String, dynamic>?;
    return Pencairan(
      id: j['id'] as int,
      jumlah: j['jumlah'] as int,
      userId: j['user_id'] as String,
      penyedia: j['penyedia'] as String,
      nomor: j['nomor'] as String,
      atasNama: j['atas_nama'] as String,
      status: j['status'] as String,
      noReferensi: j['no_referensi'] as String?,
      tanggal: DateTime.parse(j['tanggal'] as String),
      namaNasabah: n?['nama'] as String?,
    );
  }
}

class Akun {
  final String jenis, penyedia, nomor, atasNama;

  Akun({
    required this.jenis,
    required this.penyedia,
    required this.nomor,
    required this.atasNama,
  });

  factory Akun.fromJson(Map<String, dynamic> j) => Akun(
        jenis: j['jenis'] as String,
        penyedia: j['penyedia'] as String,
        nomor: j['nomor'] as String,
        atasNama: j['atas_nama'] as String,
      );
}
