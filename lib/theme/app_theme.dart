import 'package:flutter/material.dart';

class AppTheme {
  static const Color black = Color(0xFF000800); // Very deep green black
  static const Color deepGrey = Color(0xFF101810);
  static const Color grey = Color(0xFF4A5D4A);
  static const Color lightGrey = Color(0xFFD4E3D4);
  static const Color accentCyan = Color(0xFF50FF50); // Vibrant Green
  static const Color accentAmber = Color(0xFFAAFF00); // Lime/Amber hybrid
  static const Color forestGreen = Color(0xFF00A344);
  static const Color soulGreen = Color(0xFF00FF41); // Classic Matrix/Soul Green
  static const Color creamBackground = Color(0xFFF5F5DC);

  static ThemeData getTerminalTheme(Color soulColor) {
    final baseTextTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'VT323',
        fontSize: 36,
        fontWeight: FontWeight.bold,
        color: lightGrey,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'VT323',
        fontSize: 22,
        color: lightGrey,
        height: 1.1,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'VT323',
        fontSize: 20,
        color: grey,
      ),
      labelLarge: TextStyle(
        fontFamily: 'VT323',
        fontSize: 18,
        color: soulColor,
        fontWeight: FontWeight.bold,
      ),
    );

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: black,
      primaryColor: grey,
      textTheme: baseTextTheme,
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: const TextStyle(
          fontFamily: 'VT323',
          color: grey, 
          fontSize: 20,
        ),
      ),
      // Remove rounded corners globally
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: soulColor,
          foregroundColor: black,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
      ),
      dialogTheme: const DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      cardTheme: const CardThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
    );
  }
}
