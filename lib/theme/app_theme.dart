import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum GameTheme {
  classicNoir,
  sepiaNoir,
  neonNoir,
  gradientNoir,
}

extension GameThemeExtension on GameTheme {
  String get name {
    switch (this) {
      case GameTheme.classicNoir:
        return 'CLASSIC NOIR';
      case GameTheme.sepiaNoir:
        return 'SEPIA NOIR';
      case GameTheme.neonNoir:
        return 'NEON NOIR';
      case GameTheme.gradientNoir:
        return 'GRADIENT NOIR';
    }
  }
}

class ThemePalette {
  final Color background;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color primary;
  final Color onPrimary;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color cellBackground;
  final Color cellActive;
  final Color cellHighlight;
  final Color cellSameNumber;
  final Color outlineVariant;
  final Color userEntry;
  final Color error;

  const ThemePalette({
    required this.background,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.primary,
    required this.onPrimary,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.cellBackground,
    required this.cellActive,
    required this.cellHighlight,
    required this.cellSameNumber,
    required this.outlineVariant,
    required this.userEntry,
    required this.error,
  });

  static const ThemePalette classic = ThemePalette(
    background: Color(0xFF131313),
    surfaceContainer: Color(0xFF1F1F1F),
    surfaceContainerHigh: Color(0xFF2A2A2A),
    surfaceContainerHighest: Color(0xFF353535),
    primary: Color(0xFFFFFFFF),
    onPrimary: Color(0xFF2F3131),
    onSurface: Color(0xFFE2E2E2),
    onSurfaceVariant: Color(0xFFC4C7C8),
    cellBackground: Color(0xFF121212),
    cellActive: Color(0xFF2A2A2A),
    cellHighlight: Color(0xFF1A1A1A),
    cellSameNumber: Color(0xFF1E1E1E),
    outlineVariant: Color(0xFF444748),
    userEntry: Color(0xFF8A9BB0),
    error: Color(0xFFFF6B6B),
  );

  static const ThemePalette sepia = ThemePalette(
    background: Color(0xFF18120F),
    surfaceContainer: Color(0xFF29211C),
    surfaceContainerHigh: Color(0xFF362E27),
    surfaceContainerHighest: Color(0xFF433A32),
    primary: Color(0xFFE8D8C8),
    onPrimary: Color(0xFF1C1512),
    onSurface: Color(0xFFF3EBE3),
    onSurfaceVariant: Color(0xFFD2C5B8),
    cellBackground: Color(0xFF140E0C),
    cellActive: Color(0xFF2E2520),
    cellHighlight: Color(0xFF241C18),
    cellSameNumber: Color(0xFF2A201A),
    outlineVariant: Color(0xFF4F433B),
    userEntry: Color(0xFFB09F8F),
    error: Color(0xFFE07A5F),
  );

  static const ThemePalette neon = ThemePalette(
    background: Color(0xFF08070E),
    surfaceContainer: Color(0xFF121021),
    surfaceContainerHigh: Color(0xFF1B1930),
    surfaceContainerHighest: Color(0xFF242240),
    primary: Color(0xFF00F0FF),
    onPrimary: Color(0xFF04040A),
    onSurface: Color(0xFFF0F5FA),
    onSurfaceVariant: Color(0xFFA5B4FC),
    cellBackground: Color(0xFF0A0914),
    cellActive: Color(0xFF1B1930),
    cellHighlight: Color(0xFF131124),
    cellSameNumber: Color(0xFF17152B),
    outlineVariant: Color(0xFF3B3870),
    userEntry: Color(0xFFFF007F),
    error: Color(0xFFFF4D4D),
  );

  static const ThemePalette gradient = ThemePalette(
    background: Color(0xFF0A0912),
    surfaceContainer: Color(0xFF151228),
    surfaceContainerHigh: Color(0xFF211E3D),
    surfaceContainerHighest: Color(0xFF2D2A52),
    primary: Color(0xFFFFD700),
    onPrimary: Color(0xFF0F0C00),
    onSurface: Color(0xFFF7F5FA),
    onSurfaceVariant: Color(0xFFD6D3F0),
    cellBackground: Color(0xFF0C0A19),
    cellActive: Color(0xFF252145),
    cellHighlight: Color(0xFF1A1731),
    cellSameNumber: Color(0xFF201D3C),
    outlineVariant: Color(0xFF484478),
    userEntry: Color(0xFFD4AF37), // Subtle golden-bronze for user entries
    error: Color(0xFFFF6070),
  );

  ThemePalette toHighContrast() {
    return ThemePalette(
      background: const Color(0xFF000000),
      surfaceContainer: const Color(0xFF1A1A1A),
      surfaceContainerHigh: const Color(0xFF2A2A2A),
      surfaceContainerHighest: const Color(0xFF3A3A3A),
      primary: const Color(0xFFFFFFFF),
      onPrimary: const Color(0xFF000000),
      onSurface: const Color(0xFFFFFFFF),
      onSurfaceVariant: const Color(0xFFFFFFFF),
      cellBackground: const Color(0xFF000000),
      cellActive: const Color(0xFF333333),
      cellHighlight: const Color(0xFF222222),
      cellSameNumber: const Color(0xFF2E2E2E),
      outlineVariant: const Color(0xFFCCCCCC),
      userEntry: const Color(0xFF00FF00), // Vibrant green for clear contrast
      error: const Color(0xFFFF0000),     // Solid pure red
    );
  }
}

class AppTheme {
  static ThemeData buildTheme(GameTheme theme, {bool isHighContrast = false, bool isLargeFont = false}) {
    final ThemePalette palette;
    if (isHighContrast) {
      palette = ThemePalette.classic.toHighContrast();
    } else {
      switch (theme) {
        case GameTheme.classicNoir:
          palette = ThemePalette.classic;
          break;
        case GameTheme.sepiaNoir:
          palette = ThemePalette.sepia;
          break;
        case GameTheme.neonNoir:
          palette = ThemePalette.neon;
          break;
        case GameTheme.gradientNoir:
          palette = ThemePalette.gradient;
          break;
      }
    }

    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: palette.background,
      colorScheme: ColorScheme.dark(
        surface: palette.background,
        primary: palette.primary,
        onPrimary: palette.onPrimary,
        onSurface: palette.onSurface,
        outline: palette.outlineVariant,
      ),
      textTheme: _buildTextTheme(palette, isLargeFont),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }

  static TextTheme _buildTextTheme(ThemePalette palette, bool isLargeFont) {
    final double scale = isLargeFont ? 1.25 : 1.0;

    return TextTheme(
      displayLarge: GoogleFonts.montserrat(
        fontSize: 40 * scale,
        fontWeight: FontWeight.w700,
        letterSpacing: 6.0,
        color: palette.onSurface,
      ),
      headlineMedium: GoogleFonts.montserrat(
        fontSize: 24 * scale,
        fontWeight: FontWeight.w600,
        letterSpacing: 2.4,
        color: palette.onSurface,
      ),
      headlineSmall: GoogleFonts.montserrat(
        fontSize: 20 * scale,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.6,
        color: palette.onSurface,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 18 * scale,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.36,
        color: palette.onSurface,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 16 * scale,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.16,
        color: palette.onSurface,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 12 * scale,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: palette.onSurface,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 28 * scale,
        fontWeight: FontWeight.w300,
        letterSpacing: 0,
        color: palette.onSurface,
      ),
    );
  }
}
