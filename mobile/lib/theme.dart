import 'package:flutter/material.dart';

// Tokens from design/StyleGuide.dc.html
const navy = Color(0xFF0B2545);
const navyLight = Color(0xFF13315C);
const teal = Color(0xFF0B7A75); // primary action
const brandTeal = Color(0xFF13A89E); // brand mark only
const background = Color(0xFFF4F6F8);
const success = Color(0xFF17603A);
const alert = Color(0xFFA33B0B);
const muted = Color(0xFF546273); // labels
const secondaryText = Color(0xFF46566B);
const onNavy = Color(0xFFD5E0EE);
const onNavyMuted = Color(0xFFB9C9DD);
const onNavyAccent = Color(0xFF7FD6CF);
const outline = Color(0xFFB8C2D0);

ThemeData buildTheme() {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: c, width: w),
  );
  TextStyle style(double size, [FontWeight weight = FontWeight.w400]) =>
      TextStyle(fontSize: size, fontWeight: weight, color: navy, height: 1.45);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: teal, surface: Colors.white),
    scaffoldBackgroundColor: background,
    textTheme: TextTheme(
      headlineMedium: style(28, FontWeight.w700),
      titleLarge: style(20, FontWeight.w700),
      titleMedium: style(17, FontWeight.w700),
      bodyLarge: style(17),
      bodyMedium: style(16),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: navy,
      foregroundColor: Colors.white,
      titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1,
      shadowColor: navy.withValues(alpha: 0.4),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(58),
        backgroundColor: teal,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: navy,
        side: const BorderSide(color: outline),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        shape: shape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(16),
      hintStyle: const TextStyle(color: Color(0xFF66758A)),
      border: border(const Color(0xFFC3CCD8)),
      enabledBorder: border(const Color(0xFFC3CCD8)),
      focusedBorder: border(teal, 2),
    ),
  );
}
