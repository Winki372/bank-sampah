<p align="center">
  <img src="assets/icon.png" width="140" alt="Ikon Bank Sampah">
</p>
 
<h1 align="center">Bank Sampah</h1>
 
Aplikasi mobile untuk layanan setor sampah dengan penjemputan. Nasabah mengajukan setoran dari rumah, petugas menjemput dan menimbang, lalu nilainya tercatat sebagai saldo yang dapat dicairkan.
 
Proyek ini dikerjakan untuk mata kuliah Mobile Programming Kelas A, Universitas Muhammadiyah Surakarta.
 
## Daftar isi
 
- [Fitur](#fitur)
- [Alur transaksi](#alur-transaksi)
- [Teknologi](#teknologi)
- [Struktur proyek](#struktur-proyek)
- [Basis data](#basis-data)
- [Instalasi](#instalasi)
- [Keterbatasan](#keterbatasan)
- [Tim](#tim)
 
## Fitur
 
### Nasabah
- Daftar akun dan masuk
- Melihat dan mencari jenis sampah beserta harganya
- Mengajukan setoran dengan jadwal, titik GPS, dan foto
- Melihat riwayat, detail, dan nota setoran
- Mengatur rekening tujuan dan mengajukan pencairan
 
### Petugas
- Mengelola jenis sampah dan jadwal penjemputan
- Menjemput, menimbang, dan menyelesaikan setoran
- Memproses pengajuan pencairan
- Melihat ringkasan setoran dan pencairan
 
### Petugas Utama
Memiliki seluruh fitur Petugas, ditambah menambah dan mencabut akun petugas.
 
## Alur transaksi
 
```
Diajukan  ->  Dijemput  ->  Selesai  ->  Saldo bertambah
```
 
| Aturan | Ketentuan |
| --- | --- |
| Berat per setoran | maksimal 50 kg |
| Foto sampah | 1 sampai 3, dari kamera |
| Menandai dijemput | petugas maksimal 100 m dari titik jemput |
| Catatan petugas | wajib jika berat 0 atau selisih lebih dari 50% |
| Pencairan | minimal Rp 10.000, transfer di luar aplikasi |
 
## Teknologi
 
| Kebutuhan | Teknologi |
| --- | --- |
| Aplikasi | Flutter, Dart |
| Autentikasi | Supabase Auth |
| Basis data | PostgreSQL (Supabase) |
| Penyimpanan foto | Supabase Storage |
| Peta | flutter_map, OpenStreetMap |
| Lokasi | geolocator |
| Kamera | image_picker |
 
## Struktur proyek
 
```
lib/
├── main.dart
├── core/            konfigurasi, tema, model, query, widget bersama
└── features/
    ├── auth/        login dan registrasi
    ├── shell/       navigasi bawah tiap peran
    ├── nasabah/     jenis sampah, setoran, nota
    ├── petugas/     data master, proses setoran, ringkasan
    └── profil/      profil, rekening, pencairan, akun petugas
```
 
## Basis data
 
Tabel utama: `profiles`, `akun_pencairan`, `kategori`, `jenis_sampah`, `jadwal`, `setoran`, `foto_setoran`, dan `pencairan`.
 
Hak akses dijaga dengan Row Level Security: nasabah hanya dapat melihat data miliknya. Perubahan penting, seperti status setoran dan pencairan, dilakukan lewat fungsi database.
 
## Instalasi
 
Yang dibutuhkan: Flutter SDK, Android SDK, dan HP Android atau emulator.
 
```bash
git clone https://github.com/Winki372/bank-sampah.git
cd bank-sampah
flutter pub get
flutter run
```
 
Membuat APK:
 
```bash
flutter build apk --release
```
 
Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`. Koneksi Supabase diatur di `lib/core/config.dart`.
 
## Keterbatasan
 
- Lokasi GPS masih bisa dipalsukan
- Data belum diperbarui secara realtime
- Koneksi terputus saat mengunggah foto dapat menimbulkan setoran ganda
- Belum terintegrasi dengan layanan pembayaran
 
## Tim
 
Kelompok 3
 
| Nama | NIM | Tanggung jawab |
| --- | --- | --- |
| Thoriq Saiful Muhsinin | L300240029 | Fondasi, basis data, akun, profil |
| Latif Kamal Fikri | L300240024 | Fitur nasabah |
| Nabil Mukti Pradana | L300240015 | Fitur petugas |
 
