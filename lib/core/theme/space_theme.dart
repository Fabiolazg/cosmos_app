import 'package:flutter/material.dart';

class SpaceTheme {
  static const Color spaceBackground = Color(0xFF0B0E14);
  static const Color cardBackground = Color(0xFF161B26);
  static const Color accentBlue = Color(0xFF2F80ED);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF828282);
  static const Color alertOrange = Color(0xFFF2994A);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: spaceBackground,
      primaryColor: accentBlue,
      cardColor: cardBackground,
      fontFamily: 'Inter',
      appBarTheme: const AppBarTheme(
        backgroundColor: spaceBackground,
        elevation: 0,
        titleTextStyle: TextStyle(color: textPrimary, fontSize: 22, fontWeight: FontWeight.bold),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: spaceBackground,
        selectedItemColor: accentBlue,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}