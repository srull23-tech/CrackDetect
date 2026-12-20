import 'package:flutter/material.dart';

const biru = Color(0xFF2058B5);
const latar = Color(0xFFF5F8FF);
const tinta = Color(0xFF172B4D);
const judul = TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: tinta);
const keterangan = TextStyle(color: Color(0xFF526880), height: 1.5);

ThemeData temaAplikasi() {
  final bentuk = RoundedRectangleBorder(borderRadius: BorderRadius.circular(15));
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: biru, primary: biru),
    scaffoldBackgroundColor: latar,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: latar,
      foregroundColor: tinta,
      titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: tinta),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE1EAF8)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      errorMaxLines: 3,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFCBD9EB)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: biru,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(64, 52),
        shape: bentuk,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(64, 50), shape: bentuk),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Color(0xFFE0EBFF),
      height: 72,
    ),
  );
}
