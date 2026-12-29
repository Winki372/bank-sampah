import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'lokasi.dart';
import 'theme.dart';
import 'util.dart';

/// Tampilan kosong (empty state), syarat T3.
class KartuKosong extends StatelessWidget {
  final IconData icon;
  final String judul, pesan;
  const KartuKosong({
    super.key,
    required this.icon,
    required this.judul,
    required this.pesan,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Warna.mu),
            const SizedBox(height: 12),
            Text(judul,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(pesan,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Warna.mu)),
          ],
        ),
      ),
    );
  }
}

class ErrorRetry extends StatelessWidget {
  final String pesan;
  final VoidCallback onRetry;
  const ErrorRetry({super.key, required this.pesan, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 56, color: Warna.mu),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                  minimumSize: const Size(160, 44)),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

/// FutureBuilder siap pakai: loading, error + coba lagi, lalu isi.
class AsyncBody<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(T data) builder;
  final VoidCallback onRetry;
  const AsyncBody({
    super.key,
    required this.future,
    required this.builder,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return ErrorRetry(
            pesan: pesanError(snap.error!),
            onRetry: onRetry,
          );
        }
        return builder(snap.data as T);
      },
    );
  }
}

class ChipStatus extends StatelessWidget {
  final String status;
  const ChipStatus(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    Color bg = Warna.ylBg, fg = const Color(0xFF7A5A00);
    if (status == 'dijemput') {
      bg = const Color(0xFFE3EEFC);
      fg = const Color(0xFF2F6FD0);
    } else if (status == 'selesai') {
      bg = Warna.pale;
      fg = Warna.dk;
    }
    final teks = status[0].toUpperCase() + status.substring(1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(teks,
          style: TextStyle(
              color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

/// Dropdown sederhana yang tampil seperti kolom isian.
class PilihanField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  const PilihanField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

/// Peta mini OpenStreetMap: pin titik jemput + (opsional) posisi saya.
class PetaMini extends StatefulWidget {
  final double lat, lng, tinggi;
  final bool posisiSaya;

  /// Bila diisi, pin diam di tengah dan pengguna menggeser peta untuk memilih
  /// titik; callback menerima koordinat tengah peta.
  final ValueChanged<LatLng>? onPilih;
  const PetaMini({
    super.key,
    required this.lat,
    required this.lng,
    this.tinggi = 160,
    this.posisiSaya = false,
    this.onPilih,
  });

  @override
  State<PetaMini> createState() => _PetaMiniState();
}

class _PetaMiniState extends State<PetaMini> {
  final _ctrl = MapController();
  LatLng? _saya;
  StreamSubscription<Position>? _sub;

  @override
  void initState() {
    super.initState();
    if (widget.posisiSaya) _mulaiLacak();
  }

  Future<void> _mulaiLacak() async {
    try {
      final p = await ambilLokasi(); // sekaligus meminta izin lokasi
      if (!mounted) return;
      setState(() => _saya = LatLng(p.latitude, p.longitude));
      _sub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5, // perbarui tiap bergerak 5 meter
        ),
      ).listen((p) {
        if (mounted) setState(() => _saya = LatLng(p.latitude, p.longitude));
      });
    } catch (_) {
      // GPS mati atau izin ditolak: peta tetap tampil tanpa titik biru
    }
  }

  @override
  void didUpdateWidget(PetaMini lama) {
    super.didUpdateWidget(lama);
    // Koordinat berganti (mis. ambil lokasi ulang): pusatkan peta ke titik baru.
    if (widget.onPilih == null &&
        (lama.lat != widget.lat || lama.lng != widget.lng)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ctrl.move(LatLng(widget.lat, widget.lng), 16);
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  Widget _tombol(IconData ikon, VoidCallback aksi) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: FloatingActionButton.small(
          heroTag: null,
          backgroundColor: Colors.white,
          foregroundColor: Warna.dk,
          onPressed: aksi,
          child: Icon(ikon),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final titik = LatLng(widget.lat, widget.lng);
    return SizedBox(
      height: widget.tinggi,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            FlutterMap(
              mapController: _ctrl,
              options: MapOptions(
                initialCenter: titik,
                initialZoom: 16,
                onPositionChanged: widget.onPilih == null
                    ? null
                    : (kamera, olehPengguna) {
                        if (olehPengguna) widget.onPilih!(kamera.center);
                      },
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.drag |
                      InteractiveFlag.pinchZoom |
                      InteractiveFlag.doubleTapZoom,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.bank_sampah',
                ),
                MarkerLayer(markers: [
                  if (widget.onPilih == null)
                    Marker(
                      point: titik,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.location_on,
                          color: Warna.red, size: 40),
                    ),
                  if (_saya != null)
                    Marker(
                      point: _saya!,
                      width: 22,
                      height: 22,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [
                            BoxShadow(blurRadius: 4, color: Colors.black38)
                          ],
                        ),
                      ),
                    ),
                ]),
              ],
            ),
            if (widget.onPilih != null)
              IgnorePointer(
                child: Center(
                  child: Transform.translate(
                    offset: const Offset(0, -20), // ujung pin tepat di tengah
                    child: const Icon(Icons.location_on,
                        color: Warna.red, size: 40),
                  ),
                ),
              ),
            Positioned(
              right: 8,
              bottom: 8,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_saya != null)
                    _tombol(Icons.my_location,
                        () => _ctrl.move(_saya!, 17)),
                  if (widget.onPilih == null)
                    _tombol(Icons.location_on, () => _ctrl.move(titik, 16)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Judul bagian kecil di dalam halaman.
class JudulBagian extends StatelessWidget {
  final String teks;
  const JudulBagian(this.teks, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
        child: Text(teks,
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w700)),
      );
}

class BarisInfo extends StatelessWidget {
  final String label, nilai;
  const BarisInfo(this.label, this.nilai, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: Text(label,
                  style: const TextStyle(color: Warna.mu)),
            ),
            Expanded(child: Text(nilai)),
          ],
        ),
      );
}

/// Kerangka bottom sheet: Batal di kiri, aksi di kanan.
class KerangkaSheet extends StatelessWidget {
  final String judul, labelAksi;
  final bool sibuk;
  final VoidCallback onAksi;
  final List<Widget> isi;
  const KerangkaSheet({
    super.key,
    required this.judul,
    required this.labelAksi,
    required this.onAksi,
    required this.isi,
    this.sibuk = false,
  });

  @override
  Widget build(BuildContext context) {
    final kb = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + kb),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            ...isi,
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: sibuk ? null : () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: sibuk ? null : onAksi,
                    child: sibuk
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text(labelAksi),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Layar penuh untuk melihat foto: geser antar foto, cubit atau ketuk dua
/// kali untuk memperbesar.
class FotoViewer extends StatefulWidget {
  final List<String> urls;
  final int awal;
  final String judul;
  const FotoViewer({
    super.key,
    required this.urls,
    this.awal = 0,
    this.judul = 'Foto',
  });

  @override
  State<FotoViewer> createState() => _FotoViewerState();
}

class _FotoViewerState extends State<FotoViewer> {
  late final PageController _pc;
  late int _i;

  @override
  void initState() {
    super.initState();
    _i = widget.awal;
    _pc = PageController(initialPage: widget.awal);
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${widget.judul}  (${_i + 1}/${widget.urls.length})'),
      ),
      body: PageView.builder(
        controller: _pc,
        itemCount: widget.urls.length,
        onPageChanged: (i) => setState(() => _i = i),
        itemBuilder: (c, i) => InteractiveViewer(
          minScale: 1,
          maxScale: 5,
          child: Center(
            child: Image.network(
              widget.urls[i],
              fit: BoxFit.contain,
              loadingBuilder: (c, child, p) => p == null
                  ? child
                  : const Center(
                      child: CircularProgressIndicator(color: Colors.white)),
              errorBuilder: (c, e, s) => const Icon(Icons.broken_image,
                  color: Colors.white54, size: 64),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ikon sesuai kategori sampah. Kategori baru otomatis memakai ikon daur ulang.
IconData ikonKategori(String kategori) {
  switch (kategori.toLowerCase()) {
    case 'plastik':
      return Icons.local_drink;
    case 'kertas':
      return Icons.description;
    case 'logam':
      return Icons.build;
    case 'kaca':
      return Icons.wine_bar;
    case 'organik':
      return Icons.eco;
    default:
      return Icons.recycling;
  }
}