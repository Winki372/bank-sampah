import 'package:flutter/material.dart';

class Warna {
  static const dk = Color(0xFF1B5E3A);
  static const gr = Color(0xFF2E9E5B);
  static const yl = Color(0xFFF9C74F);
  static const mint = Color(0xFFC3FFCE);
  static const bg = Color(0xFFF2FAF5);
  static const lt = Color(0xFFEBF3EE);
  static const tx = Color(0xFF161D1A);
  static const mu = Color(0xFF717975);
  static const pale = Color(0xFFD9F3E3);
  static const red = Color(0xFFBA1A1A);
  static const redBg = Color(0xFFFDE7E7);
  static const ylBg = Color(0xFFFFF3D0);
}

ThemeData buatTema() {
  final bentuk = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Warna.gr,
      primary: Warna.dk,
      secondary: Warna.gr,
      error: Warna.red,
    ),
    scaffoldBackgroundColor: Warna.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Warna.dk,
      foregroundColor: Colors.white,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Warna.pale,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Warna.dk,
        minimumSize: const Size.fromHeight(48),
        shape: bentuk,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: bentuk,
      ),
    ),
  );
}
