import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography scale for Voyago.
///
/// Display text uses Poppins (rounded, friendly geometric sans — good for
/// a travel/lifestyle brand). Body text uses Inter for high legibility in
/// dense booking forms and details. Keep the scale here; widgets should
/// only ever reference AppTextStyles, never GoogleFonts directly.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle get _displayBase => GoogleFonts.poppins();
  static TextStyle get _bodyBase => GoogleFonts.inter();

  // Display / Headings ----------------------------------------------------
  static TextStyle h1 = _displayBase.copyWith(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  static TextStyle h2 = _displayBase.copyWith(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.25,
  );

  static TextStyle h3 = _displayBase.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  static TextStyle h4 = _displayBase.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Body --------------------------------------------------------------
  static TextStyle bodyLarge = _bodyBase.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static TextStyle bodyMedium = _bodyBase.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  static TextStyle bodySmall = _bodyBase.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    height: 1.4,
  );

  // Labels / buttons ----------------------------------------------------
  static TextStyle buttonLarge = _displayBase.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textOnDark,
  );

  static TextStyle label = _bodyBase.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static TextStyle caption = _bodyBase.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
    letterSpacing: 0.2,
  );

  // Brand / splash --------------------------------------------------------
  static TextStyle brandTitle = _displayBase.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textOnDark,
    letterSpacing: 0.5,
  );

  static TextStyle brandTagline = _bodyBase.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textOnDarkMuted,
    letterSpacing: 1.5,
  );

  // Price -------------------------------------------------------------
  static TextStyle price = _displayBase.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryNavy,
  );
}
