import 'package:flutter/material.dart';

import 'app_colors.dart';
export 'app_colors.dart';

ThemeData get lightTheme => buildAppTheme(Brightness.light);
ThemeData get darkTheme => buildAppTheme(Brightness.dark);
ThemeData buildAppTheme(Brightness brightness) {
  final c = AppColors(brightness);
  final scheme = ColorScheme.fromSeed(seedColor: c.rose, brightness: brightness)
      .copyWith(
        surface: c.surface,
        onSurface: c.textPrimary,
        primary: c.primary,
        onPrimary: c.dark ? ink : Colors.white,
        primaryContainer: c.primarySoft,
        onPrimaryContainer: c.textPrimary,
        secondary: c.secondary,
        onSecondary: ink,
        error: c.error,
        outline: c.textSecondary,
        outlineVariant: c.surfaceAlt,
        onSurfaceVariant: c.textSecondary,
        surfaceContainerHighest: c.surfaceAlt,
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'AuringSans',
    fontFamilyFallback: const ['AuringArabic'],
  );
  TextStyle bold(double size, double spacing) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: spacing,
  );
  RoundedRectangleBorder shape(double r) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));
  final text = base.textTheme
      .copyWith(
        headlineMedium: bold(28, -.8),
        headlineSmall: bold(20, -.35),
        titleLarge: bold(20, -.35),
        displaySmall: bold(36, -.8),
        displayMedium: bold(48, -.8),
        displayLarge: bold(58, -.8),
        bodyLarge: const TextStyle(fontSize: 15),
        bodyMedium: const TextStyle(fontSize: 14),
        labelLarge: const TextStyle(fontWeight: FontWeight.w700),
        titleMedium: const TextStyle(fontWeight: FontWeight.w700),
      )
      .apply(
        fontFamily: 'AuringSans',
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
      );
  return base.copyWith(
    textTheme: text,
    extensions: [AppGradients.from(c)],
    scaffoldBackgroundColor: c.background,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: c.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 70,
      backgroundColor: c.surface,
      indicatorColor: c.primarySoft,
      labelTextStyle: WidgetStatePropertyAll(
        text.bodyMedium!.copyWith(fontSize: 11),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surfaceAlt,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: shape(15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: shape(15),
      ),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      shape: shape(19),
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
    ),
    listTileTheme: ListTileThemeData(shape: shape(13)),
    chipTheme: base.chipTheme.copyWith(
      shape: shape(999),
      selectedColor: c.primarySoft,
    ),
    dividerTheme: DividerThemeData(color: c.surfaceAlt, thickness: 1),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.textPrimary,
      contentTextStyle: TextStyle(color: c.background),
      shape: shape(13),
    ),
  );
}
