import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,

      fontFamily: 'Cairo',

      colorSchemeSeed: const Color(0xFF2196F3),
      brightness: Brightness.light,

      appBarTheme: const AppBarTheme(centerTitle: true),

      cardTheme: const CardThemeData(elevation: 0),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,

      fontFamily: 'Cairo',

      colorSchemeSeed: const Color.fromARGB(255, 33, 114, 243),
      brightness: Brightness.dark,

      appBarTheme: const AppBarTheme(centerTitle: true),

      cardTheme: const CardThemeData(elevation: 0),
    );
  }
}
