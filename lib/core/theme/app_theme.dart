import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/features/settings/domain/app_settings.dart';

class AppTheme {
  const AppTheme._();

  static const Color accent = Color(0xFF2DD4FF);
  static const Color good = Color(0xFF34D399);
  static const Color warn = Color(0xFFFBBF24);
  static const Color bad = Color(0xFFF87171);

  static ThemeData build(AppThemeMode mode) {
    final isDark = mode != AppThemeMode.light;
    final Color background;
    final Color surface;
    switch (mode) {
      case AppThemeMode.dark:
        background = const Color(0xFF0B0F14);
        surface = const Color(0xFF151B23);
      case AppThemeMode.amoled:
        background = const Color(0xFF000000);
        surface = const Color(0xFF0E0E10);
      case AppThemeMode.light:
        background = const Color(0xFFF2F5F9);
        surface = const Color(0xFFFFFFFF);
    }
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: isDark ? Brightness.dark : Brightness.light,
    ).copyWith(surface: surface);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Scale factor for sizes so the same layout works from 7" to 12"+ head units.
class Responsive {
  const Responsive._();

  static double scale(BuildContext context) {
    final shortest = MediaQuery.of(context).size.shortestSide;
    return (shortest / 600).clamp(0.9, 1.7).toDouble();
  }
}
