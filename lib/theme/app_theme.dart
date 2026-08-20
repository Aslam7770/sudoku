import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Cinematic Noir color palette from Stitch design system.
class AppColors {
  // Core surfaces
  static const Color background = Color(0xFF131313);
  static const Color surface = Color(0xFF131313);
  static const Color surfaceContainerLowest = Color(0xFF0E0E0E);
  static const Color surfaceContainerLow = Color(0xFF1B1B1B);
  static const Color surfaceContainer = Color(0xFF1F1F1F);
  static const Color surfaceContainerHigh = Color(0xFF2A2A2A);
  static const Color surfaceContainerHighest = Color(0xFF353535);
  static const Color surfaceBright = Color(0xFF393939);

  // Text
  static const Color onSurface = Color(0xFFE2E2E2);
  static const Color onSurfaceVariant = Color(0xFFC4C7C8);

  // Primary (pure white = glow / active)
  static const Color primary = Color(0xFFFFFFFF);
  static const Color onPrimary = Color(0xFF2F3131);

  // Grid colours
  static const Color cellBackground = Color(0xFF121212);
  static const Color cellBorderInner = Color(0xFF404040);
  static const Color cellBorderBox = Color(0xFF262626);
  static const Color cellActive = Color(0xFF2A2A2A);

  // Outline
  static const Color outline = Color(0xFF8E9192);
  static const Color outlineVariant = Color(0xFF444748);
}

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.surface,
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        onSurface: AppColors.onSurface,
        outline: AppColors.outline,
      ),
      textTheme: _buildTextTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }

  static TextTheme _buildTextTheme() {
    return TextTheme(
      // display — Montserrat 700, 40px, 0.15em tracking
      displayLarge: GoogleFonts.montserrat(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        letterSpacing: 6.0,
        color: AppColors.onSurface,
      ),
      // headline — Montserrat 600, 24px, 0.1em tracking
      headlineMedium: GoogleFonts.montserrat(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 2.4,
        color: AppColors.onSurface,
      ),
      // headline mobile — Montserrat 600, 20px, 0.08em tracking
      headlineSmall: GoogleFonts.montserrat(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.6,
        color: AppColors.onSurface,
      ),
      // body lg — Inter 400, 18px
      bodyLarge: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.36,
        color: AppColors.onSurface,
      ),
      // body md — Inter 400, 16px
      bodyMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.16,
        color: AppColors.onSurface,
      ),
      // label sm — Inter 600, 12px, 0.05em tracking, uppercase
      labelSmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: AppColors.onSurface,
      ),
      // Number grid — Inter 300, 28px
      titleLarge: GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w300,
        letterSpacing: 0,
        color: AppColors.onSurface,
      ),
    );
  }
}
