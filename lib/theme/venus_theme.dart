import 'package:flutter/material.dart';

const venusInk = Color(0xFF011C40);
const venusNavy = Color(0xFF023859);
const venusBlue = Color(0xFF26658C);
const venusTeal = Color(0xFF54ACBF);
const venusIce = Color(0xFFA7EBF2);

ThemeData venusTheme() => ThemeData(
  useMaterial3: true,
  colorScheme:
      ColorScheme.fromSeed(
        seedColor: venusBlue,
        brightness: Brightness.light,
      ).copyWith(
        primary: venusNavy,
        secondary: venusTeal,
        surface: const Color(0xFFF8FBFC),
        onSurface: venusInk,
      ),
  scaffoldBackgroundColor: const Color(0xFFF8FBFC),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    foregroundColor: venusInk,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white.withValues(alpha: .85),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: venusTeal),
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    height: 64,
    backgroundColor: Colors.white,
    indicatorColor: venusIce.withValues(alpha: .55),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
);
