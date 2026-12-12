import 'package:flutter/material.dart';

// Kumpulan warna dan gaya global agar tampilan aplikasi tetap konsisten
abstract final class MochiTheme {
  static const Color primary = Color(0xFFAD4055);
  static const Color honey = Color(0xFFA86D25);
  static const Color canvas = Color(0xFFFFF3EC);
  static const Color ink = Color(0xFF30242A);
  static const Color muted = Color(0xFF746066);
  static const Color outline = Color(0xFFE1CBC4);

  static const Color border = Color(0xFFE1CBC4);
  static const Color softPink = Color(0xFFF2DDE0);
  static const Color segmentSelectedPink = Color(0xFFF1BEC6);
  static const Color honeySoft = Color(0xFFF4E7CB);
  static const Color success = Color(0xFF527B65);
  static const Color successSoft = Color(0xFFE2EFE7);

  static const Color expiry = Color(0xFF9A5D45);
  static const Color expirySoft = Color(0xFFF2E4DE);

  static const Color chartSafe = Color(0xFF5F866F);
  static const Color chartLow = Color(0xFFD09A49);
  static const Color chartExpired = Color(0xFFAA6857);
  static const Color chartIn = Color(0xFF5F866F);
  static const Color chartOut = Color(0xFFC06C5F);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: honey,
      surface: const Color(0xFFFFFCFA),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: canvas,
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: ink),
        titleLarge: TextStyle(
          color: ink,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFFFFBF8),
        selectedColor: segmentSelectedPink,
        side: const BorderSide(color: outline),
        shape: const StadiumBorder(side: BorderSide(color: outline)),
        labelStyle: const TextStyle(
          color: ink,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        secondaryLabelStyle: const TextStyle(
          color: ink,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        hintStyle: const TextStyle(color: muted, fontSize: 13),
        filled: true,
        fillColor: const Color(0xFFFFFCFA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary, width: 1.6),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
