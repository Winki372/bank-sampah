<p align="center">
  <img src="assets/icon.png" width="140" alt="Ikon Bank Sampah">
</p>
 
<h1 align="center">Bank Sampah</h1>
 
Aplikasi mobile untuk layanan setor sampah dengan penjemputan. Nasabah mengajukan setoran dari rumah, petugas menjemput dan menimbang, lalu nilainya tercatat sebagai saldo yang dapat dicairkan.
 
Proyek ini dikerjakan untuk mata kuliah Mobile Programming Kelas A, Universitas Muhammadiyah Surakarta.
 
## Daftar isi
 
- [Latar belakang](#latar-belakang)
- [Peran pengguna](#peran-pengguna)
- [Fitur](#fitur)
- [Alur transaksi](#alur-transaksi)
- [Aturan dan validasi](#aturan-dan-validasi)
- [Teknologi](#teknologi)
- [Struktur proyek](#struktur-proyek)
- [Basis data](#basis-data)
- [Keamanan](#keamanan)
- [Instalasi](#instalasi)
- [Mencoba aplikasi](#mencoba-aplikasi)
- [Pemecahan masalah](#pemecahan-masalah)
- [Keterbatasan](#keterbatasan)
- [Tim](#tim)
 
## Latar belakang
 
Pada bank sampah konvensional, nasabah harus membawa sendiri sampahnya, harga sering tidak diketahui di awal, dan tabungan dicatat manual di buku. Aplikasi ini menjawabnya dengan tiga hal:
 
- Daftar harga per kilogram bisa dilihat sebelum menyetor.
- Sampah dijemput di titik yang ditentukan nasabah.
- Setiap setoran dan pencairan tercatat beserta statusnya.
 
## Peran pengguna
 
| Peran | Cara mendapatkannya | Kewenangan utama |
| --- | --- | --- |
| Nasabah | daftar sendiri di aplikasi | menyetor sampah dan mencairkan saldo |
| Petugas | dibuat oleh Petugas Utama | mengelola data, menjemput, menimbang, membayar |
| Petugas Utama | diangkat lewat SQL | semua hak petugas, ditambah mengelola akun petugas |
 
Setiap akun baru otomatis menjadi nasabah. Setelah masuk, aplikasi menampilkan menu sesuai peran.
 
## Fitur
 
### Nasabah
 
| Tab | Yang bisa dilakukan |
| --- | --- |
| Jenis Sampah | melihat harga, mencari nama, menyaring kering atau basah, membaca deskripsi dan ketentuan pemilahan |
| Ajukan | memilih jenis dan jadwal, mengisi perkiraan berat, mengambil titik GPS, menggeser peta, memotret sampah |
| Setoran | melihat riwayat dan status, membuka detail, memperbesar foto, melihat nota |
| Profil | melihat saldo, mengubah data diri, mengatur rekening, mencairkan saldo, melihat riwayat pencairan, membaca panduan |
 
Rekening tujuan yang didukung:
 
- E-wallet: DANA, OVO, GoPay, ShopeePay
- Bank: BCA, BRI, BNI, Mandiri, BSI
 
### Petugas
 
| Tab | Yang bisa dilakukan |
| --- | --- |
| Jenis | menambah, mengubah, menghapus, dan mencari jenis sampah beserta harganya |
| Jadwal | menambah, mengubah, dan menghapus jadwal penjemputan |
| Setoran | menyaring setoran per status, menandai dijemput, menimbang, menyelesaikan, memproses pencairan |
| Ringkasan | jumlah setoran per status, pencairan, total dana dicairkan, berat per jenis sampah |
| Profil | melihat data akun dan membaca panduan |
 
Jenis sampah yang sudah pernah dipakai setoran tidak dihapus, hanya dinonaktifkan, sehingga riwayat lama tetap utuh. Jadwal yang sudah dipakai tidak bisa dihapus.
 
### Petugas Utama
 
Memiliki seluruh fitur Petugas, ditambah menu **Kelola Akun Petugas** di tab Profil untuk menambah petugas baru (dengan password sementara) dan mencabut peran petugas.
 
## Alur transaksi
 
### Setoran
 
```
Diajukan  ->  Dijemput  ->  Selesai  ->  Saldo bertambah
```
 
| Status | Dipicu oleh | Yang terjadi |
| --- | --- | --- |
| Diajukan | nasabah mengirim setoran | jenis, jadwal, berat perkiraan, lokasi, dan foto tersimpan |
| Dijemput | petugas menekan Tandai dijemput | jarak diperiksa, koordinat petugas dicatat |
| Selesai | petugas menyimpan berat aktual | harga saat itu dikunci, total dihitung, nota tersedia |
 
Nilai setoran dihitung dari **berat aktual x harga per kg**. Harga disimpan pada setoran tersebut, jadi perubahan harga di kemudian hari tidak mengubah nota lama.
 
### Pencairan
 
1. Nasabah mengisi rekening atau e-wallet di Profil.
2. Nasabah mengajukan jumlah yang ingin dicairkan.
3. Petugas mentransfer di luar aplikasi.
4. Petugas mengisi nomor referensi dari bukti transfer.
5. Status berubah menjadi selesai dan nomor referensi terlihat di riwayat.
 
### Saldo
 
```
Saldo = total setoran selesai - total pencairan
```
 
Saldo tidak disimpan sebagai angka tersendiri, melainkan dihitung oleh database setiap kali diminta. Pencairan yang masih diajukan sudah ikut mengurangi saldo, sehingga uang yang sama tidak bisa diajukan dua kali.
 
## Aturan dan validasi
 
| Bagian | Ketentuan |
| --- | --- |
| Password | minimal 6 karakter |
| Nama | minimal 3 huruf |
| Nomor HP | 9 sampai 15 digit |
| Nomor rekening | 6 sampai 20 digit |
| Berat perkiraan | lebih dari 0, maksimal 50 kg |
| Berat aktual | 0 sampai 50 kg |
| Foto sampah | 1 sampai 3, dari kamera, maksimal 2 MB per foto |
| Pemilahan | nasabah wajib mencentang bahwa sampah sudah dipilah |
| Menandai dijemput | petugas maksimal 100 m dari titik jemput |
| Catatan petugas | wajib jika berat 0 atau selisih lebih dari 50% |
| Pencairan | minimal Rp 10.000 dan tidak melebihi saldo |
 
## Teknologi
 
| Kebutuhan | Teknologi |
| --- | --- |
| Aplikasi | Flutter, Dart |
| Autentikasi | Supabase Auth |
| Basis data | PostgreSQL (Supabase) |
| Penyimpanan foto | Supabase Storage |
| Peta | flutter_map, latlong2, OpenStreetMap |
| Lokasi | geolocator |
| Kamera | image_picker |
 
Alur data secara garis besar:
 
```
Aplikasi Flutter
   |-- Supabase Auth      login dan sesi
   |-- PostgreSQL         tabel, aturan akses, fungsi
   |-- Supabase Storage   foto setoran
   |-- OpenStreetMap      gambar peta
```
 
## Struktur proyek
 
```
lib/
├── main.dart                 titik awal, inisialisasi Supabase
├── core/
│   ├── config.dart           alamat dan publishable key Supabase
│   ├── db.dart               klien Supabase
│   ├── models.dart           model data
│   ├── repo.dart             query yang dipakai bersama
│   ├── lokasi.dart           pengambilan GPS dan izinnya
│   ├── theme.dart            warna dan tema
│   ├── util.dart             format rupiah, tanggal, pesan error
│   └── widgets.dart          komponen bersama, peta, penampil foto
└── features/
    ├── auth/                 gerbang sesi, login, registrasi
    ├── shell/                navigasi bawah nasabah dan petugas
    ├── nasabah/              jenis sampah, ajukan setoran, riwayat, nota
    ├── petugas/              jenis sampah, jadwal, setoran, ringkasan
    └── profil/               profil, rekening, pencairan, akun petugas
```
 
## Basis data
 
### Tabel
 
| Tabel | Isi |
| --- | --- |
| `profiles` | nama, email, peran, nomor HP, alamat |
| `akun_pencairan` | rekening atau e-wallet, satu per nasabah |
| `kategori` | kategori sampah, kelompok, ketentuan pemilahan |
| `jenis_sampah` | nama, harga per kg, deskripsi, status aktif |
| `jadwal` | tanggal, jam, area penjemputan |
| `setoran` | transaksi setoran, lokasi, berat, status, total |
| `foto_setoran` | lokasi file foto tiap setoran |
| `pencairan` | jumlah, tujuan, status, nomor referensi |
 
### Fungsi
 
| Fungsi | Kegunaan |
| --- | --- |
| `ajukan_setoran` | membuat setoran baru setelah memeriksa isinya |
| `tandai_dijemput` | memeriksa jarak, lalu mengubah status |
| `selesaikan_setoran` | mencatat berat aktual dan menghitung total |
| `get_saldo` | menghitung saldo nasabah |
| `ajukan_pencairan` | memeriksa minimal dan saldo |
| `proses_pencairan` | menyimpan nomor referensi transfer |
| `jadikan_petugas`, `cabut_petugas` | mengatur peran petugas |
| `ringkasan` | menyusun data halaman Ringkasan |
 
## Keamanan
 
- **Row Level Security** aktif: nasabah hanya dapat membaca datanya sendiri.
- Status setoran dan pencairan tidak bisa diubah langsung dari aplikasi, harus lewat fungsi database yang memeriksa peran dan aturan.
- Foto disimpan di bucket privat. Nasabah hanya bisa mengunggah ke foldernya sendiri.
- Password dikelola Supabase Auth dan disimpan dalam bentuk hash.
- Aplikasi hanya memakai publishable key. Secret key tidak boleh dimasukkan ke repositori.
 
## Instalasi
 
### Kebutuhan
 
- Flutter SDK (Dart 3.13.5 atau lebih baru)
- Android SDK
- HP Android atau emulator
- Koneksi internet
 
### Menjalankan
 
```bash
git clone https://github.com/Winki372/bank-sampah.git
cd bank-sampah
flutter pub get
flutter run
```
 
### Membuat APK
 
```bash
flutter build apk --release
```
 
Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`.
 
### Koneksi Supabase
 
Alamat proyek dan publishable key diatur di `lib/core/config.dart`. Skrip pembuatan basis data belum disertakan di repositori, jadi untuk memakai proyek Supabase lain, tabel, fungsi, aturan akses, dan bucket `foto-setoran` perlu dibuat lebih dulu. Opsi **Confirm email** pada Supabase Auth harus dimatikan.
 
### Izin Android
 
| Izin | Dipakai untuk |
| --- | --- |
| Internet | terhubung ke Supabase dan memuat peta |
| Kamera | memotret sampah |
| Lokasi | titik jemput dan pemeriksaan jarak petugas |
 
## Mencoba aplikasi
 
Urutan untuk melihat seluruh alur dari awal sampai akhir:
 
1. Masuk sebagai petugas, pastikan sudah ada jenis sampah dan jadwal.
2. Daftar akun nasabah, lalu ajukan setoran.
3. Masuk sebagai petugas, buka setoran tersebut, tekan **Tandai dijemput**.
4. Tekan **Selesaikan Setoran** dan isi berat aktual.
5. Masuk sebagai nasabah, cek saldo dan nota.
6. Isi rekening, lalu ajukan pencairan.
7. Masuk sebagai petugas, proses pencairan dengan nomor referensi.
 
## Pemecahan masalah
 
| Gejala | Penyebab dan solusi |
| --- | --- |
| Muncul "GPS mati" | aktifkan lokasi di pengaturan HP |
| Muncul "Izin lokasi ditolak" | izinkan lokasi di pengaturan aplikasi |
| Tidak bisa menandai dijemput | petugas masih lebih dari 100 m dari titik jemput |
| Halaman Ajukan kosong | petugas belum menambahkan jadwal |
| Tidak bisa mencairkan saldo | rekening belum diisi atau saldo di bawah Rp 10.000 |
| Perlu konfirmasi email saat daftar | matikan **Confirm email** di Supabase |
 
## Keterbatasan
 
- Lokasi GPS masih bisa dipalsukan.
- Data belum diperbarui secara realtime.
- Koneksi terputus saat mengunggah foto dapat menimbulkan setoran ganda.
- Setoran dan pencairan yang sudah diajukan belum bisa dibatalkan.
- Belum terintegrasi dengan layanan pembayaran.
- Dikembangkan untuk Android, platform lain belum diuji.
 
## Tim
 
Kelompok 3
 
| Nama | NIM | Tanggung jawab |
| --- | --- | --- |
| Thoriq Saiful Muhsinin | L300240029 | Fondasi, basis data, akun, profil |
| Latif Kamal Fikri | L300240024 | Fitur nasabah |
| Nabil Mukti Pradana | L300240015 | Fitur petugas |
 
