import 'package:geolocator/geolocator.dart';

import 'util.dart';

/// Fitur perangkat (F6): mengambil koordinat GPS saat ini.
Future<Position> ambilLokasi() async {
  final aktif = await Geolocator.isLocationServiceEnabled();
  if (!aktif) {
    throw AppError('GPS mati. Aktifkan lokasi di pengaturan HP.');
  }
  var izin = await Geolocator.checkPermission();
  if (izin == LocationPermission.denied) {
    izin = await Geolocator.requestPermission();
  }
  if (izin == LocationPermission.denied ||
      izin == LocationPermission.deniedForever) {
    throw AppError('Izin lokasi ditolak. Izinkan di pengaturan aplikasi.');
  }
  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      timeLimit: Duration(seconds: 20),
    ),
  );
}
