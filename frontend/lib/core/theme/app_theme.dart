import 'package:flutter/material.dart';

/// Warna PEKA, diambil dari desain Figma.
/// Tiga warna teks disesuaikan sedikit supaya terbaca jelas di atas latar krim
/// (nilai aslinya dicatat di komentar).
class PekaColors {
  static const krim = Color(0xFFFFFDF8); // latar layar
  static const beige = Color(0xFFF7F1E5); // kartu dan kolom isian
  static const cokelat = Color(0xFF4A3423); // warna utama: tombol, judul
  static const cokelatTeks = Color(0xFF75604F); // teks sekunder (asli #A38F82, terlalu pucat)
  static const garis = Color(0xFFD8CBBD); // garis dan batas
  static const kuning = Color(0xFFFDF2C5); // kotak peringatan
  static const merahMuda = Color(0xFFF59699); // aksen: grafik dan penanda
  static const merahMudaTeks = Color(0xFFB4455A); // tautan (asli #DD7D8D, terlalu pucat)
  static const abuFoto = Color(0xFFE0DEDB); // latar foto kosong
  static const bahaya = Color(0xFFD01010); // hapus dan keluar (asli #F51212)
}

class AppTheme {
  static ThemeData get terang {
    const skema = ColorScheme(
      brightness: Brightness.light,
      primary: PekaColors.cokelat,
      onPrimary: PekaColors.krim,
      secondary: PekaColors.merahMuda,
      onSecondary: PekaColors.cokelat,
      error: PekaColors.bahaya,
      onError: Colors.white,
      surface: PekaColors.krim,
      onSurface: PekaColors.cokelat,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: skema,
      scaffoldBackgroundColor: PekaColors.krim,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}