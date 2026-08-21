import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final ThemeData appTheme = ThemeData(
  scaffoldBackgroundColor: const Color(0xFF0a1a10),
  colorScheme: const ColorScheme.dark(
    primary: Color(0xFF36e27b),
    secondary: Color(0xFF36e27b),
    surface: Color(0xFF142218),
    onPrimary: Colors.black,
    onSurface: Colors.white,
    outline: Color(0xFF1e3526),
  ),
  textTheme: GoogleFonts.splineSansTextTheme().apply(
    bodyColor: Colors.white,
    displayColor: Colors.white,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: const Color(0xFF0a1a10),
    elevation: 0,
    scrolledUnderElevation: 0,
    iconTheme: const IconThemeData(color: Colors.white),
    titleTextStyle: GoogleFonts.splineSans(
      color: Colors.white,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF36e27b),
      foregroundColor: Colors.black,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: const Color(0xFF1b2e23),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ),
  datePickerTheme: DatePickerThemeData(
    backgroundColor: const Color(0xFF0f2218),
    surfaceTintColor: Colors.transparent,
    headerBackgroundColor: const Color(0xFF142218),

    dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return const Color(0xFF36e27b);
      return Colors.transparent;
    }),
    dayForegroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return Colors.black;
      return Colors.white;
    }),
    todayBackgroundColor: WidgetStateProperty.all(
        const Color(0xFF36e27b).withValues(alpha: 0.2)),
    todayForegroundColor: WidgetStateProperty.all(const Color(0xFF36e27b)),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    confirmButtonStyle: ButtonStyle(
      foregroundColor: WidgetStateProperty.all(Colors.black),
      backgroundColor: WidgetStateProperty.all(const Color(0xFF36e27b)),
    ),
    cancelButtonStyle: ButtonStyle(
      foregroundColor: WidgetStateProperty.all(const Color(0xFF7aad8e)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFF142218),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFF1e3526), width: 1.2),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFF1e3526), width: 1.2),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFF36e27b), width: 1.5),
    ),
    labelStyle: const TextStyle(color: Color(0xFF7aad8e)),
    hintStyle: const TextStyle(color: Color(0xFF4a7a5e)),
    errorStyle: const TextStyle(color: Color(0xFFe86060)),
  ),
);
