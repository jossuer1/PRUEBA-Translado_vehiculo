import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const navy = Color(0xff0a2040),
      blue = Color(0xff135afa),
      green = Color(0xff087751),
      red = Color(0xffba2938);
  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: blue,
      primary: blue,
      onSurface: navy,
      surface: Colors.white,
      error: red,
    ),
    scaffoldBackgroundColor: const Color(0xfff2f6fc),
    appBarTheme: const AppBarTheme(
      backgroundColor: navy,
      foregroundColor: Colors.white,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xffdfe7f2)),
      ),
    ),
  );
}
