import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Warna PEKA, diambil dari desain Figma.
class PekaColors {
  static const krim = Color(0xFFFFFDF8); // latar layar
  static const beige = Color(0xFFF7F1E5); // kartu dan kolom isian
  static const cokelat = Color(0xFF4A3423); // warna utama: tombol, judul
  static const cokelatTeks = Color(0xFF75604F); // teks sekunder
  static const garis = Color(0xFFD8CBBD); // garis dan batas
  static const kuning = Color(0xFFFDF2C5); // kotak peringatan
  static const merahMuda = Color(0xFFF59699); // aksen: grafik dan penanda
  static const merahMudaTeks = Color(0xFFB4455A); // tautan
  static const abuFoto = Color(0xFFE0DEDB); // latar foto kosong
  static const bahaya = Color(0xFFD01010); // hapus dan keluar
}

class AppTheme {
  static TextStyle logo({double fontSize = 32}) {
    return GoogleFonts.playfairDisplay(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: PekaColors.cokelat,
      letterSpacing: 3.5,
    );
  }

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
      textTheme: ThemeData.light().textTheme.apply(
        fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
        bodyColor: PekaColors.cokelat,
        displayColor: PekaColors.cokelat,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: PekaColors.krim,
        foregroundColor: PekaColors.cokelat,
        elevation: 0,
        centerTitle: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PekaColors.cokelat,
          foregroundColor: PekaColors.krim,
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PekaColors.beige,
        hintStyle: const TextStyle(color: PekaColors.cokelatTeks, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: PekaColors.cokelat, width: 1.2),
        ),
      ),
    );
  }
}
