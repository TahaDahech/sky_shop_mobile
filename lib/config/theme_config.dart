import 'package:flutter/material.dart';

/// Central place to configure the app theme.
ThemeData buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    platform: TargetPlatform.iOS, // Force iOS-style navigation and back buttons
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4A9FCC),
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFF8FAFC),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF4A9FCC)), // App brand color for back button
      titleTextStyle: TextStyle(
        color: Color(0xFF1E293B),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );
}

