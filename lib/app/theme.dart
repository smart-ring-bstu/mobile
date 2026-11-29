import 'package:flutter/material.dart';

ThemeData buildAppTheme() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF5267D8),
    ),
    scaffoldBackgroundColor: const Color(0xFFF5F6FA),
    fontFamily: 'Roboto',
  );
}