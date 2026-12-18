import 'package:flutter/material.dart';

abstract final class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'SF Pro Display',
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B62)),
    appBarTheme: const AppBarTheme(centerTitle: false),
    cardTheme: const CardThemeData(elevation: 1, margin: EdgeInsets.zero),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
