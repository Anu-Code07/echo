import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'echo_colors.dart';
import 'echo_radii.dart';
import 'echo_typography.dart';

abstract final class EchoTheme {
  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: EchoColors.hero,
      onPrimary: EchoColors.canvas,
      secondary: EchoColors.fab,
      onSecondary: EchoColors.canvas,
      surface: EchoColors.canvas,
      onSurface: EchoColors.ink,
      error: Color(0xFFE53935),
      onError: EchoColors.canvas,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: EchoColors.canvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: EchoColors.canvas,
        foregroundColor: EchoColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      textTheme: TextTheme(
        displayLarge: EchoTypography.hero(),
        displayMedium: EchoTypography.display(),
        titleLarge: EchoTypography.title(),
        bodyLarge: EchoTypography.body(),
        bodyMedium: EchoTypography.caption(),
        labelLarge: EchoTypography.button(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: EchoColors.canvas,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EchoRadii.md),
          borderSide: const BorderSide(color: EchoColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EchoRadii.md),
          borderSide: const BorderSide(color: EchoColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EchoRadii.md),
          borderSide: const BorderSide(color: EchoColors.hero, width: 2),
        ),
        hintStyle: EchoTypography.body(color: EchoColors.mute),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: EchoColors.fab,
        foregroundColor: EchoColors.canvas,
        elevation: 0,
      ),
      dividerColor: EchoColors.line,
      splashColor: EchoColors.hero.withValues(alpha: 0.08),
      highlightColor: EchoColors.hero.withValues(alpha: 0.04),
    );
  }
}
