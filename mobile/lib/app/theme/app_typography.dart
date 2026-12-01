import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Tipografía RPG: Cinzel para títulos, Nunito para UI.
abstract final class AppTypography {
  static TextTheme textTheme = TextTheme(
    displayLarge: GoogleFonts.cinzel(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      color: const Color(AppColors.textPrimary),
    ),
    displayMedium: GoogleFonts.cinzel(
      fontSize: 26,
      fontWeight: FontWeight.bold,
      color: const Color(AppColors.textPrimary),
    ),
    headlineMedium: GoogleFonts.cinzel(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: const Color(AppColors.textPrimary),
    ),
    titleLarge: GoogleFonts.nunito(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: const Color(AppColors.textPrimary),
    ),
    titleMedium: GoogleFonts.nunito(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: const Color(AppColors.textPrimary),
    ),
    bodyLarge: GoogleFonts.nunito(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: const Color(AppColors.textPrimary),
    ),
    bodyMedium: GoogleFonts.nunito(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: const Color(AppColors.textSecondary),
    ),
    labelLarge: GoogleFonts.nunito(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: const Color(AppColors.textPrimary),
    ),
  );
}
