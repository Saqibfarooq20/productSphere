import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const _seed = Color(0xFF6750A4);

  static ThemeData get light => ThemeData(
    useMaterial3:    true,
    colorSchemeSeed: _seed,
    brightness:      Brightness.light,
    fontFamily:      'Roboto',
    cardTheme: CardThemeData(
      elevation:    2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
  );

  static ThemeData get dark => ThemeData(
    useMaterial3:    true,
    colorSchemeSeed: _seed,
    brightness:      Brightness.dark,
    fontFamily:      'Roboto',
    cardTheme: CardThemeData(
      elevation:    4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
  );
}